// Copyright (c) 2018-present The Alive2 Authors.
// Distributed under the MIT license that can be found in the LICENSE file.

#include "llvm_util/llvm2alive.h"
#include "ir/x86_intrinsics.h"
#include "llvm_util/known_fns.h"
#include "llvm_util/utils.h"
#include "util/config.h"
#include "util/sort.h"
#include "llvm/ADT/SmallVector.h"
#include "llvm/Analysis/MemoryBuiltins.h"
#include "llvm/Analysis/ValueTracking.h"
#include "llvm/Analysis/VectorUtils.h"
#include "llvm/IR/CFG.h"
#include "llvm/IR/GetElementPtrTypeIterator.h"
#include "llvm/IR/GlobalVariable.h"
#include "llvm/IR/InlineAsm.h"
#include "llvm/IR/InstVisitor.h"
#include "llvm/IR/InstrTypes.h"
#include "llvm/IR/Instructions.h"
#include "llvm/IR/IntrinsicsRISCV.h"
#include "llvm/IR/IntrinsicsX86.h"
#include "llvm/IR/Operator.h"
#include "llvm/Support/ModRef.h"
#include "llvm/TargetParser/Triple.h"
#include <algorithm>
#include <sstream>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <vector>

using namespace llvm_util;
using namespace IR;
using namespace util;
using namespace std;
using llvm::cast, llvm::dyn_cast, llvm::isa;
using llvm::LLVMContext;

namespace {

FpRoundingMode parse_rounding(llvm::Instruction &i) {
  std::optional<llvm::RoundingMode> rm;
  bool overriding = false;
  if (auto *fp = dyn_cast<llvm::ConstrainedFPIntrinsic>(&i)) {
    rm = fp->getRoundingMode();
  } else if (auto *ii = dyn_cast<llvm::IntrinsicInst>(&i);
             ii && ii->getIntrinsicID() == llvm::Intrinsic::fptrunc_round) {
    auto *md = cast<llvm::MetadataAsValue>(ii->getArgOperand(1))->getMetadata();
    rm = llvm::convertStrToRoundingMode(cast<llvm::MDString>(md)->getString());
    overriding = true;
  }
  if (!rm.has_value())
    return {};
  FpRoundingMode::Mode mode;
  switch (*rm) {
  case llvm::RoundingMode::Dynamic:           mode = FpRoundingMode::Dynamic; break;
  case llvm::RoundingMode::NearestTiesToAway: mode = FpRoundingMode::RNA; break;
  case llvm::RoundingMode::NearestTiesToEven: mode = FpRoundingMode::RNE; break;
  case llvm::RoundingMode::TowardNegative:    mode = FpRoundingMode::RTN; break;
  case llvm::RoundingMode::TowardPositive:    mode = FpRoundingMode::RTP; break;
  case llvm::RoundingMode::TowardZero:        mode = FpRoundingMode::RTZ; break;
  default: UNREACHABLE();
  }
  return FpRoundingMode(mode, overriding);
}

bool is_constrained(llvm::Instruction &i) {
  return isa<llvm::ConstrainedFPIntrinsic>(&i);
}

FpExceptionMode parse_exceptions(llvm::Instruction &i) {
  auto *fp = dyn_cast<llvm::ConstrainedFPIntrinsic>(&i);
  if (!fp || !fp->getExceptionBehavior().has_value())
    return {};
  switch (*fp->getExceptionBehavior()) {
  case llvm::fp::ebIgnore:  return FpExceptionMode::Ignore;
  case llvm::fp::ebMayTrap: return FpExceptionMode::MayTrap;
  case llvm::fp::ebStrict:  return FpExceptionMode::Strict;
  default: UNREACHABLE();
  }
}

FCmp::Cond parse_fcmp_cond(llvm::FCmpInst::Predicate pred) {
  FCmp::Cond cond;
  switch (pred) {
  case llvm::CmpInst::FCMP_OEQ:   cond = FCmp::OEQ; break;
  case llvm::CmpInst::FCMP_OGT:   cond = FCmp::OGT; break;
  case llvm::CmpInst::FCMP_OGE:   cond = FCmp::OGE; break;
  case llvm::CmpInst::FCMP_OLT:   cond = FCmp::OLT; break;
  case llvm::CmpInst::FCMP_OLE:   cond = FCmp::OLE; break;
  case llvm::CmpInst::FCMP_ONE:   cond = FCmp::ONE; break;
  case llvm::CmpInst::FCMP_ORD:   cond = FCmp::ORD; break;
  case llvm::CmpInst::FCMP_UEQ:   cond = FCmp::UEQ; break;
  case llvm::CmpInst::FCMP_UGT:   cond = FCmp::UGT; break;
  case llvm::CmpInst::FCMP_UGE:   cond = FCmp::UGE; break;
  case llvm::CmpInst::FCMP_ULT:   cond = FCmp::ULT; break;
  case llvm::CmpInst::FCMP_ULE:   cond = FCmp::ULE; break;
  case llvm::CmpInst::FCMP_UNE:   cond = FCmp::UNE; break;
  case llvm::CmpInst::FCMP_UNO:   cond = FCmp::UNO; break;
  case llvm::CmpInst::FCMP_TRUE:  cond = FCmp::TRUE; break;
  case llvm::CmpInst::FCMP_FALSE: cond = FCmp::FALSE; break;
  default:
    UNREACHABLE();
  }
  return cond;
}

bool hit_limits;
unsigned constexpr_idx;
unsigned copy_idx;
unsigned alignopbundle_idx;
unsigned metadata_idx;
unsigned range_idx;

#define PARSE_UNOP()                       \
  auto ty = llvm_type2alive(i.getType());  \
  auto val = get_operand(i.getOperand(0)); \
  if (!ty || !val)                         \
    return error(i)

#define PARSE_BINOP()                     \
  auto ty = llvm_type2alive(i.getType()); \
  auto a = get_operand(i.getOperand(0));  \
  auto b = get_operand(i.getOperand(1));  \
  if (!ty || !a || !b)                    \
    return error(i)

#define PARSE_TRIOP()                     \
  auto ty = llvm_type2alive(i.getType()); \
  auto a = get_operand(i.getOperand(0));  \
  auto b = get_operand(i.getOperand(1));  \
  auto c = get_operand(i.getOperand(2));  \
  if (!ty || !a || !b || !c)              \
    return error(i)

#define PARSE_QUADOP()                    \
  auto ty = llvm_type2alive(i.getType()); \
  auto a = get_operand(i.getOperand(0));  \
  auto b = get_operand(i.getOperand(1));  \
  auto c = get_operand(i.getOperand(2));  \
  auto d = get_operand(i.getOperand(3));  \
  if (!ty || !a || !b || !c || !d)        \
    return error(i)


class llvm2alive_ : public llvm::InstVisitor<llvm2alive_, unique_ptr<Instr>> {
  BasicBlock *BB;
  Function *alive_fn;
  llvm::Function &f;
  const llvm::TargetLibraryInfo &TLI;
  /// True if converting a source function, false when converting a target
  /// function.
  bool IsSrc;
  vector<llvm::Instruction*> i_constexprs;
  const vector<GlobalVariable*> &gvsInSrc;
  vector<pair<Phi*, llvm::PHINode*>> todo_phis;
  const Instr *insert_constexpr_before = nullptr;
  ostream *out;
  // (LLVM alloca, Alive2 alloc)
  map<const llvm::AllocaInst*, Alloc*> allocs;


  using RetTy = unique_ptr<Instr>;

  auto DL() const { return f.getParent()->getDataLayout(); }

  template <typename T>
  uint64_t alignment(T &i, llvm::Type *ty) const {
    auto a = i.getAlign().value();
    return a != 0 ? a : DL().getABITypeAlign(ty).value();
  }

  template <typename T>
  uint64_t pref_alignment(T &i, llvm::Type *ty) const {
    auto a = i.getAlign().value();
    return a != 0 ? a : DL().getPrefTypeAlign(ty).value();
  }

  Value* convert_constexpr(llvm::ConstantExpr *cexpr) {
    llvm::Instruction *newI = cexpr->getAsInstruction();
    newI->setName("__constexpr_" + to_string(constexpr_idx++));
    i_constexprs.push_back(newI);

    // don't bother if the number of instructions exploded
    if (constexpr_idx > 5'000) {
      hit_limits = true;
      *out << "ERROR: Too many constants\n";
      return {};
    }

    auto ptr = this->visit(*newI);
    if (!ptr)
      return nullptr;

    auto i = ptr.get();
    if (insert_constexpr_before)
      BB->addInstrAt(std::move(ptr), insert_constexpr_before, true);
    else
      BB->addInstr(std::move(ptr));
    return i;
  }

  Value* copy_inserter(AggregateValue *ag) {
    auto v = make_unique<UnaryOp>(*const_cast<Type *>(&ag->getType()),
                                  "%__copy_" + to_string(copy_idx++), *ag,
                                  UnaryOp::Copy);
    auto val = v.get();
    if (insert_constexpr_before)
      BB->addInstrAt(std::move(v), insert_constexpr_before, true);
    else
      BB->addInstr(std::move(v));
    return val;
  }

  auto get_operand(llvm::Value *v) {
    return llvm_util::get_operand(v,
        [this](auto I) { return convert_constexpr(I); },
        [this](auto ag) { return copy_inserter(ag); },
        [this](auto fn) { return register_fn_decl(fn, nullptr); });
  }

  RetTy NOP(llvm::Instruction &i) {
    // some NOP instruction
    assert(i.getType()->isVoidTy());
    return make_unique<Assume>(*make_intconst(0, 1), Assume::WellDefined);
  }

  RetTy mkUnreach() {
    return make_unique<Assume>(*make_intconst(0, 1), Assume::AndNonPoison);
  }

  // Encode the attributes of an intrinsic call's argument that constrain its
  // value: range and noundef. An argument with a range attribute is replaced
  // by the constrained value.
  void handleIntrinsicArgAttrs(const llvm::CallBase &i, unsigned idx,
                               Value *&arg) {
    bool noundef = i.paramHasAttr(idx, llvm::Attribute::NoUndef);
    if (noundef)
      BB->addInstr(make_unique<Assume>(*arg, Assume::WellDefined));

    // LLVM discards attributes written on an intrinsic's declaration, so
    // only the call site can have a range.
    auto range = i.getParamAttr(idx, llvm::Attribute::Range);
    if (range.isValid())
      arg = handleRangeAttr(range, *arg, noundef);
  }

  // Arguments are given in call order.
  void handleIntrinsicArgAttrs(const llvm::CallBase &i,
                               const std::initializer_list<Value **> &args) {
    unsigned idx = 0;
    for (auto **arg : args)
      handleIntrinsicArgAttrs(i, idx++, *arg);
  }

public:
  llvm2alive_(llvm::Function &f, const llvm::TargetLibraryInfo &TLI, bool IsSrc,
              const vector<GlobalVariable*> &gvsInSrc)
      : f(f), TLI(TLI), IsSrc(IsSrc), gvsInSrc(gvsInSrc),
        out(&get_outs()) {}

  ~llvm2alive_() {
    reset_state();
    for (auto &inst : i_constexprs) {
      inst->deleteValue();
    }
  }

  RetTy visitUnaryOperator(llvm::UnaryOperator &i) {
    PARSE_UNOP();
    FpUnaryOp::Op op;
    switch (i.getOpcode()) {
    case llvm::Instruction::FNeg: op = FpUnaryOp::FNeg; break;
    default:
      return error(i);
    }
    return make_unique<FpUnaryOp>(*ty, value_name(i), *val, op, parse_fmath(i),
                                  parse_rounding(i), parse_exceptions(i));
  }

  RetTy visitBinaryOperator(llvm::BinaryOperator &i) {
    PARSE_BINOP();
    BinOp::Op alive_op;
    FpBinOp::Op fp_op;
    bool is_fp = false;
    switch (i.getOpcode()) {
    case llvm::Instruction::Add:  alive_op = BinOp::Add; break;
    case llvm::Instruction::Sub:  alive_op = BinOp::Sub; break;
    case llvm::Instruction::Mul:  alive_op = BinOp::Mul; break;
    case llvm::Instruction::SDiv: alive_op = BinOp::SDiv; break;
    case llvm::Instruction::UDiv: alive_op = BinOp::UDiv; break;
    case llvm::Instruction::SRem: alive_op = BinOp::SRem; break;
    case llvm::Instruction::URem: alive_op = BinOp::URem; break;
    case llvm::Instruction::Shl:  alive_op = BinOp::Shl; break;
    case llvm::Instruction::AShr: alive_op = BinOp::AShr; break;
    case llvm::Instruction::LShr: alive_op = BinOp::LShr; break;
    case llvm::Instruction::And:  alive_op = BinOp::And; break;
    case llvm::Instruction::Or:   alive_op = BinOp::Or; break;
    case llvm::Instruction::Xor:  alive_op = BinOp::Xor; break;
    case llvm::Instruction::FAdd: fp_op = FpBinOp::FAdd; is_fp = true; break;
    case llvm::Instruction::FSub: fp_op = FpBinOp::FSub; is_fp = true; break;
    case llvm::Instruction::FMul: fp_op = FpBinOp::FMul; is_fp = true; break;
    case llvm::Instruction::FDiv: fp_op = FpBinOp::FDiv; is_fp = true; break;
    case llvm::Instruction::FRem: fp_op = FpBinOp::FRem; is_fp = true; break;
    default:
      return error(i);
    }

    if (is_fp)
      return
        make_unique<FpBinOp>(*ty, value_name(i), *a, *b, fp_op, parse_fmath(i),
                             parse_rounding(i), parse_exceptions(i));

    unsigned flags = BinOp::None;
    if (isa<llvm::OverflowingBinaryOperator>(i) && i.hasNoSignedWrap())
      flags |= BinOp::NSW;
    if (isa<llvm::OverflowingBinaryOperator>(i) && i.hasNoUnsignedWrap())
      flags |= BinOp::NUW;
    if (isa<llvm::PossiblyExactOperator>(i) && i.isExact())
      flags = BinOp::Exact;
    if (const auto *PDI = dyn_cast<llvm::PossiblyDisjointInst>(&i)) {
      if (PDI->isDisjoint())
        flags |= BinOp::Disjoint;
    }
    return make_unique<BinOp>(*ty, value_name(i), *a, *b, alive_op, flags);
  }

  RetTy visitCastInst(llvm::CastInst &i) {
    PARSE_UNOP();
    {
      ConversionOp::Op op;
      bool has_non_fp = true;
      switch (i.getOpcode()) {
      case llvm::Instruction::SExt:      op = ConversionOp::SExt; break;
      case llvm::Instruction::ZExt:      op = ConversionOp::ZExt; break;
      case llvm::Instruction::Trunc:     op = ConversionOp::Trunc; break;
      case llvm::Instruction::BitCast:   op = ConversionOp::BitCast; break;
      case llvm::Instruction::PtrToInt:  op = ConversionOp::Ptr2Int; break;
      case llvm::Instruction::PtrToAddr: op = ConversionOp::Ptr2Addr; break;
      case llvm::Instruction::IntToPtr:  op = ConversionOp::Int2Ptr; break;
      default: has_non_fp = false; break;
      }
      if (has_non_fp) {
        unsigned flags = 0;
        if (const auto *NNI = dyn_cast<llvm::PossiblyNonNegInst>(&i)) {
          if (NNI->hasNonNeg())
            flags |= ConversionOp::NNEG;
        } else if (const auto *TI = dyn_cast<llvm::TruncInst>(&i)) {
          if (TI->hasNoUnsignedWrap())
            flags |= ConversionOp::NUW;
          if (TI->hasNoSignedWrap())
            flags |= ConversionOp::NSW;
        }
        return make_unique<ConversionOp>(*ty, value_name(i), *val, op, flags);
      }
    }

    FpConversionOp::Op op;
    unsigned flags = 0;
    if (const auto *NNI = dyn_cast<llvm::PossiblyNonNegInst>(&i)) {
      if (NNI->hasNonNeg())
        flags |= FpConversionOp::NNEG;
    }
    switch (i.getOpcode()) {
    case llvm::Instruction::SIToFP:  op = FpConversionOp::SIntToFP; break;
    case llvm::Instruction::UIToFP:  op = FpConversionOp::UIntToFP; break;
    case llvm::Instruction::FPToSI:  op = FpConversionOp::FPToSInt; break;
    case llvm::Instruction::FPToUI:  op = FpConversionOp::FPToUInt; break;
    case llvm::Instruction::FPExt:   op = FpConversionOp::FPExt; break;
    case llvm::Instruction::FPTrunc: op = FpConversionOp::FPTrunc; break;
    default:
      return error(i);
    }
    return make_unique<FpConversionOp>(*ty, value_name(i), *val, op,
                                       FpRoundingMode{}, FpExceptionMode{},
                                       flags, parse_fmath(i));
  }

  RetTy visitFreezeInst(llvm::FreezeInst &i) {
    PARSE_UNOP();
    return make_unique<Freeze>(*ty, value_name(i), *val);
  }

  RetTy visitCallInst(llvm::CallInst &i, bool approx = false) {
    vector<Value *> args;
    for (auto &arg : i.args()) {
      auto a = get_operand(arg);
      if (!a)
        return error(i);
      args.emplace_back(a);
    }

    auto fn = i.getCalledFunction();

    auto ty = llvm_type2alive(i.getType());
    if (!ty)
      return error(i);

    unsigned vararg_idx = -1u;

    // record fn decl in case there are indirect calls to this function
    // elsewhere
    auto fn_decl = fn;
    // Fetch decls from type punned calls
    if (!fn_decl) {
      if (auto fn = dyn_cast<llvm::Function>(i.getCalledOperand()))
        fn_decl = i.getModule()->getFunction(fn->getName());
    }
    if (fn_decl) {
      // @llvm.assert is not special as far as LLVM is concerned, but in
      // Alive we treat it as an alias for the simple
      // (non-operand-bundle) version of @llvm.assume. its reason for
      // existing is that the optimizer is not free to remove
      // @llvm.assert, as it is @llvm.assume
      if (fn_decl->getName() == "llvm.assert") {
        auto &ctx = i.getContext();
        auto expected_ty
          = llvm::FunctionType::get(llvm::Type::getVoidTy(ctx),
                                    { llvm::Type::getInt1Ty(ctx) }, false);
        if (!fn || fn->getFunctionType() != expected_ty)
          return error(i);
        return make_unique<Assume>(*args.at(0), Assume::AndNonPoison);
      }

      // it's UB if there's a mismatch in the number of function arguments
      if (( fn_decl->isVarArg() && i.arg_size() < fn_decl->arg_size()) ||
          (!fn_decl->isVarArg() && i.arg_size() != fn_decl->arg_size())) {
        auto unreach = mkUnreach();
        if (ty->isVoid())
          return unreach;
        BB->addInstr(std::move(unreach));
        return make_unique<UnaryOp>(*ty, value_name(i), *get_poison(*ty),
                                    UnaryOp::Copy);
      }

      if (!register_fn_decl(fn_decl, &args))
        return error(i);
    }

    // Use the type of the call rather than that of the callee. If these don't
    // match, the call is UB.
    if (i.getFunctionType()->isVarArg())
      vararg_idx = i.getFunctionType()->getNumParams();

    FnAttrs attrs;
    vector<ParamAttrs> param_attrs;

    parse_fn_attrs(i, attrs);

    if (auto op = dyn_cast<llvm::FPMathOperator>(&i)) {
      if (op->hasNoNaNs())
        attrs.set(FnAttrs::NNaN);
    }

    if (!approx) {
      auto [known, approx0]
        = known_call(i, TLI, *BB, args, std::move(attrs), param_attrs);
      approx = approx0;
      if (known)
        return std::move(known);
    }

    unique_ptr<FnCall> call;
    Value *fnptr = nullptr;

    if (auto *iasm = dyn_cast<llvm::InlineAsm>(i.getCalledOperand())) {
      assert(!approx);
      if (!iasm->canThrow())
        attrs.set(FnAttrs::NoThrow);
      call = make_unique<InlineAsm>(*ty, value_name(i),
                                    (std::string)iasm->getAsmString(),
                                    (std::string)iasm->getConstraintString(),
                                    std::move(attrs));
    } else {
      if (!fn) {
        if (!(fnptr = get_operand(i.getCalledOperand())))
          return error(i);
      } else if (fn->getName().starts_with("__llvm_profile_"))
        return NOP(i);

      call = make_unique<FnCall>(*ty, value_name(i),
                                 fn ? '@' + fn->getName().str() : string(),
                                 std::move(attrs), fnptr, vararg_idx);
    }

    auto attrs_callsite = i.getAttributes();
    auto attrs_fndef = fn ? fn->getAttributes() : llvm::AttributeList();

    unique_ptr<Instr> ret_val;

    for (uint64_t argidx = 0, nargs = i.arg_size(); argidx < nargs; ++argidx) {
      auto &arg = args.at(argidx);
      ParamAttrs pattr = argidx < param_attrs.size() ? param_attrs[argidx]
                                                     : ParamAttrs();

      unsigned attr_argidx = llvm::AttributeList::FirstArgIndex + argidx;
      approx |= !handleParamAttrs(attrs_callsite.getAttributes(attr_argidx),
                                  pattr, &arg, true);
      if (fn && argidx < fn->arg_size())
        approx |= !handleParamAttrs(attrs_fndef.getAttributes(attr_argidx),
                                    pattr, &arg, true);
      setDefaultByValAlign(pattr, i.getParamByValType(argidx));

      if (i.paramHasAttr(argidx, llvm::Attribute::NoUndef)) {
        if (i.getArgOperand(argidx)->getType()->isAggregateType())
          // TODO: noundef aggregate should be supported; it can have undef
          // padding
          return errorAttr(i.getAttributeAtIndex(argidx, llvm::Attribute::NoUndef));
      }
      call->addArg(*arg, std::move(pattr));
    }

    // The call may be replaced with one to a vector variant of the function.
    // We don't know the relationship between the two functions.
    approx |= i.hasFnAttr("vector-function-abi-variant");

    call->setApproximated(approx);
    call->setTailCallSite(parse_fn_tailcall(i));

    unique_ptr<Instr> val = std::move(call);
    auto range_check = [&](const auto &attr) {
      auto *ptr = val.get();
      BB->addInstr(std::move(val));
      val = handleRangeAttrNoInsert(attr, *ptr);
    };

    if (fn_decl && fn_decl->hasRetAttribute(llvm::Attribute::Range))
      range_check(fn_decl->getRetAttribute(llvm::Attribute::Range));
    if (i.hasRetAttr(llvm::Attribute::Range))
      range_check(i.getRetAttr(llvm::Attribute::Range));

    return val;
  }

  RetTy visitMemSetInst(llvm::MemSetInst &i) {
    auto ptr = get_operand(i.getRawDest());
    auto val = get_operand(i.getValue());
    auto bytes = get_operand(i.getLength());
    // TODO: add isvolatile
    if (!ptr || !val || !bytes)
      return error(i);

    handleIntrinsicArgAttrs(i, {&ptr, &val, &bytes});

    return make_unique<Memset>(*ptr, *val, *bytes,
                               i.getDestAlign().valueOrOne().value(),
                               parse_fn_tailcall(i));
  }

  RetTy visitMemTransferInst(llvm::MemTransferInst &i) {
    auto dst = get_operand(i.getRawDest());
    auto src = get_operand(i.getRawSource());
    auto bytes = get_operand(i.getLength());
    // TODO: add isvolatile
    if (!dst || !src || !bytes)
      return error(i);

    handleIntrinsicArgAttrs(i, {&dst, &src, &bytes});

    return make_unique<Memcpy>(*dst, *src, *bytes,
                               i.getDestAlign().valueOrOne().value(),
                               i.getSourceAlign().valueOrOne().value(),
                               isa<llvm::MemMoveInst>(&i),
                               parse_fn_tailcall(i));
  }

  RetTy visitICmpInst(llvm::ICmpInst &i) {
    PARSE_BINOP();
    ICmp::Cond cond;
    switch (i.getPredicate()) {
    case llvm::CmpInst::ICMP_EQ:  cond = ICmp::EQ; break;
    case llvm::CmpInst::ICMP_NE:  cond = ICmp::NE; break;
    case llvm::CmpInst::ICMP_UGT: cond = ICmp::UGT; break;
    case llvm::CmpInst::ICMP_UGE: cond = ICmp::UGE; break;
    case llvm::CmpInst::ICMP_ULT: cond = ICmp::ULT; break;
    case llvm::CmpInst::ICMP_ULE: cond = ICmp::ULE; break;
    case llvm::CmpInst::ICMP_SGT: cond = ICmp::SGT; break;
    case llvm::CmpInst::ICMP_SGE: cond = ICmp::SGE; break;
    case llvm::CmpInst::ICMP_SLT: cond = ICmp::SLT; break;
    case llvm::CmpInst::ICMP_SLE: cond = ICmp::SLE; break;
    default:
      UNREACHABLE();
    }
    return make_unique<ICmp>(*ty, value_name(i), cond, *a, *b,
                             i.hasSameSign() ? ICmp::SameSign : ICmp::None);
  }

  RetTy visitFCmpInst(llvm::FCmpInst &i) {
    PARSE_BINOP();
    auto cond = parse_fcmp_cond(i.getPredicate());
    return make_unique<FCmp>(*ty, value_name(i), cond, *a, *b, parse_fmath(i),
                             parse_exceptions(i), false);
  }

  RetTy visitSelectInst(llvm::SelectInst &i) {
    PARSE_TRIOP();
    return make_unique<Select>(*ty, value_name(i), *a, *b, *c, parse_fmath(i));
  }

  RetTy visitExtractValueInst(llvm::ExtractValueInst &i) {
    auto ty = llvm_type2alive(i.getType());
    auto val = get_operand(i.getAggregateOperand());
    if (!ty || !val)
      return error(i);

    auto inst = make_unique<ExtractValue>(*ty, value_name(i), *val);

    auto *valty = &val->getType();
    for (auto idx : i.indices()) {
      auto *aty = valty->getAsAggregateType();
      unsigned idx_with_paddings = aty->paddedIndex(idx);
      inst->addIdx(idx_with_paddings);
      valty = &aty->getChild(idx_with_paddings);
    }

    return inst;
  }

  RetTy visitInsertValueInst(llvm::InsertValueInst &i) {
    auto ty = llvm_type2alive(i.getType());
    auto val = get_operand(i.getAggregateOperand());
    auto elt = get_operand(i.getInsertedValueOperand());
    if (!ty || !val || !elt)
      return error(i);

    auto inst = make_unique<InsertValue>(*ty, value_name(i), *val, *elt);

    for (auto idx : i.indices()) {
      auto *aty = ty->getAsAggregateType();
      unsigned idx_with_paddings = aty->paddedIndex(idx);
      inst->addIdx(idx_with_paddings);
      ty = &aty->getChild(idx_with_paddings);
    }

    return inst;
  }

  RetTy visitAllocaInst(llvm::AllocaInst &i) {
    auto ty = llvm_type2alive(i.getType());
    if (!ty)
      return error(i);

    Value *mul = nullptr;
    if (i.isArrayAllocation()) {
      if (!(mul = get_operand(i.getArraySize())))
        return error(i);
    }

    auto typesz = DL().getTypeAllocSize(i.getAllocatedType());
    // TODO: scalable alloca
    if (typesz.isScalable())
      return error(i);

    auto size = make_intconst(typesz, 64);
    auto alloc = make_unique<Alloc>(*ty, value_name(i), *size, mul,
                      pref_alignment(i, i.getAllocatedType()));
    allocs.emplace(&i, alloc.get());
    return alloc;
  }

  RetTy visitGetElementPtrInst(llvm::GetElementPtrInst &i) {
    auto ty = llvm_type2alive(i.getType());
    auto ptr = get_operand(i.getPointerOperand());
    if (!ty || !ptr)
      return error(i);

    auto gep =
        make_unique<GEP>(*ty, value_name(i), *ptr, i.isInBounds(),
                         i.hasNoUnsignedSignedWrap(), i.hasNoUnsignedWrap());
    auto gep_struct_ofs = [&i, this](llvm::StructType *sty, llvm::Value *ofs) {
      llvm::Value *vals[] = { llvm::ConstantInt::getFalse(i.getContext()), ofs };
      return this->DL().getIndexedOffsetInType(sty, { vals, 2 });
    };

    // reference: GEPOperator::accumulateConstantOffset()
    for (auto I = llvm::gep_type_begin(i), E = llvm::gep_type_end(i);
         I != E; ++I) {
      auto op = get_operand(I.getOperand());
      if (!op)
        return error(i);

      if (auto structTy = I.getStructTypeOrNull()) {
        auto opty = I.getOperand()->getType();
        auto ofs_ty = llvm::IntegerType::get(i.getContext(), 64);

        if (auto opvty = dyn_cast<llvm::VectorType>(opty)) {
          // TODO: scalable splat struct indices
          if (isa<llvm::ScalableVectorType>(opvty))
            return error(i);
          vector<llvm::Constant *> offsets;

          for (unsigned i = 0; i < opvty->getElementCount().getKnownMinValue();
               ++i) {
            auto *constofs
              = cast<llvm::Constant>(I.getOperand())->getAggregateElement(i);
            offsets.push_back(llvm::ConstantInt::get(ofs_ty,
                (uint64_t)gep_struct_ofs(structTy, constofs)));
          }

          auto ofs_vector = llvm::ConstantVector::get(
            { offsets.data(), offsets.size() });
          gep->addIdx(1, *get_operand(ofs_vector));
        } else {
          gep->addIdx(1, *make_intconst(
              gep_struct_ofs(structTy, I.getOperand()), 64));
        }
        continue;
      }

      auto stride = I.getSequentialElementStride(DL());
      gep->addIdx(stride.getKnownMinValue(), *op,
                  stride.isScalable() ? get_scalable_type() : nullptr);
    }
    return gep;
  }

  RetTy visitLoadInst(llvm::LoadInst &i) {
    // TODO: Add support for isVolatile(), getOrdering()
    if (!i.isSimple())
      return error(i);
    PARSE_UNOP();
    return
      make_unique<Load>(*ty, value_name(i), *val, alignment(i, i.getType()));
  }

  RetTy visitStoreInst(llvm::StoreInst &i) {
    // TODO: Add support for isVolatile(), getOrdering()
    if (!i.isSimple())
      return error(i);
    auto val = get_operand(i.getValueOperand());
    auto ptr = get_operand(i.getPointerOperand());
    if (!val || !ptr)
      return error(i);
    return make_unique<Store>(*ptr, *val,
                              alignment(i, i.getValueOperand()->getType()));
  }

  RetTy visitPHINode(llvm::PHINode &i) {
    auto ty = llvm_type2alive(i.getType());
    if (!ty)
      return error(i);

    auto phi = make_unique<Phi>(*ty, value_name(i), parse_fmath(i));
    todo_phis.emplace_back(phi.get(), &i);
    return phi;
  }

  RetTy visitUncondBrInst(llvm::UncondBrInst &i) {
    return make_unique<Branch>(getBB(i.getSuccessor(0)));
  }

  RetTy visitCondBrInst(llvm::CondBrInst &i) {
    auto &dst_true = getBB(i.getSuccessor(0));
    auto &dst_false = getBB(i.getSuccessor(1));
    auto cond = get_operand(i.getCondition());
    if (!cond)
      return error(i);
    return make_unique<Branch>(*cond, dst_true, dst_false);
  }

  RetTy visitSwitchInst(llvm::SwitchInst &i) {
    auto cond = get_operand(i.getCondition());
    if (!cond)
      return error(i);
    auto op = make_unique<Switch>(*cond, getBB(i.getDefaultDest()));

    for (auto &Case : i.cases()) {
      op->addTarget(*get_operand(Case.getCaseValue()),
                    getBB(Case.getCaseSuccessor()));
    }
    return op;
  }

  RetTy visitReturnInst(llvm::ReturnInst &i) {
    if (i.getNumOperands() == 0) {
      assert(i.getType()->isVoidTy());
      return make_unique<Return>(Type::voidTy, Value::voidVal);
    }

    auto ty = llvm_type2alive(i.getOperand(0)->getType());
    auto val = get_operand(i.getOperand(0));
    if (!ty || !val)
      return error(i);

    auto *Fn = i.getFunction();
    if (Fn->hasRetAttribute(llvm::Attribute::Range))
      val = handleRangeAttr(Fn->getRetAttribute(llvm::Attribute::Range), *val);

    return make_unique<Return>(*ty, *val);
  }

  RetTy visitUnreachableInst(llvm::UnreachableInst &i) {
    return mkUnreach();
  }

  RetTy visitIntrinsicInst(llvm::IntrinsicInst &i) {
    RetTy ret;
    switch (i.getIntrinsicID()) {
    case llvm::Intrinsic::assume:
    {
      unsigned n = i.getNumOperandBundles();
      for (unsigned j = 0; j < n; ++j) {
        auto bundle = i.getOperandBundleAt(j);
        llvm::StringRef name = bundle.getTagName();
        if (name == "noundef") {
          // Currently it is unclear whether noundef bundle takes single op.
          // Be conservative & simply assume it can take arbitrary num of ops.
          for (unsigned j = 0; j < bundle.Inputs.size(); ++j) {
            llvm::Value *v = bundle.Inputs[j].get();
            auto *av = get_operand(v);
            if (!av)
              return error(i);

            BB->addInstr(make_unique<Assume>(*av, Assume::WellDefined));
          }
        }
        else if (name == "dereferenceable") {
          auto *ptr   = get_operand(bundle.Inputs[0].get());
          auto *bytes = get_operand(bundle.Inputs[1].get());
          if (!ptr || !bytes)
            return error(i);

          BB->addInstr(make_unique<Assume>(vector<Value*>{ptr, bytes},
                                           Assume::Dereferenceable));
        }
        else if (name == "align") {
          auto *aptr         = get_operand(bundle.Inputs[0].get());
          llvm::Value *align = bundle.Inputs[1].get();
          auto *aalign       = get_operand(align);
          if (!aptr || !aalign || align->getType()->getIntegerBitWidth() > 64)
            return error(i);

          if (bundle.Inputs.size() >= 3) {
            assert(bundle.Inputs.size() == 3);
            auto gep = make_unique<GEP>(
                aptr->getType(),
                "%#align_adjustedptr" + to_string(alignopbundle_idx++),
                *aptr, false, false, false);
            gep->addIdx(-1ull, *get_operand(bundle.Inputs[2].get()));

            aptr = gep.get();
            BB->addInstr(std::move(gep));
          }

          BB->addInstr(make_unique<Assume>(vector<Value*>{aptr, aalign},
                                           Assume::Align));
        }
        else if (name == "nonnull") {
          auto *ptr = get_operand(bundle.Inputs[0].get());
          if (!ptr)
            return error(i);

          BB->addInstr(make_unique<Assume>(*ptr, Assume::NonNull));
        }
        else if (name == "cold" || name == "ignore") {
          // Not relevant for correctness
        } else {
          return error(i);
        }
      }
      PARSE_UNOP();
      return make_unique<Assume>(*val, Assume::AndNonPoison);
    }
    case llvm::Intrinsic::sadd_with_overflow:
    case llvm::Intrinsic::uadd_with_overflow:
    case llvm::Intrinsic::ssub_with_overflow:
    case llvm::Intrinsic::usub_with_overflow:
    case llvm::Intrinsic::smul_with_overflow:
    case llvm::Intrinsic::umul_with_overflow:
    case llvm::Intrinsic::sadd_sat:
    case llvm::Intrinsic::uadd_sat:
    case llvm::Intrinsic::ssub_sat:
    case llvm::Intrinsic::usub_sat:
    case llvm::Intrinsic::sshl_sat:
    case llvm::Intrinsic::ushl_sat:
    case llvm::Intrinsic::cttz:
    case llvm::Intrinsic::ctlz:
    case llvm::Intrinsic::umin:
    case llvm::Intrinsic::umax:
    case llvm::Intrinsic::smin:
    case llvm::Intrinsic::smax:
    case llvm::Intrinsic::abs:
    case llvm::Intrinsic::ucmp:
    case llvm::Intrinsic::scmp:
    case llvm::Intrinsic::clmul:
    case llvm::Intrinsic::pext:
    case llvm::Intrinsic::pdep:
    case llvm::Intrinsic::umulh:
    case llvm::Intrinsic::smulh: {
      PARSE_BINOP();
      handleIntrinsicArgAttrs(i, {&a, &b});
      BinOp::Op op;
      switch (i.getIntrinsicID()) {
      case llvm::Intrinsic::sadd_with_overflow: op=BinOp::SAdd_Overflow; break;
      case llvm::Intrinsic::uadd_with_overflow: op=BinOp::UAdd_Overflow; break;
      case llvm::Intrinsic::ssub_with_overflow: op=BinOp::SSub_Overflow; break;
      case llvm::Intrinsic::usub_with_overflow: op=BinOp::USub_Overflow; break;
      case llvm::Intrinsic::smul_with_overflow: op=BinOp::SMul_Overflow; break;
      case llvm::Intrinsic::umul_with_overflow: op=BinOp::UMul_Overflow; break;
      case llvm::Intrinsic::sadd_sat: op = BinOp::SAdd_Sat; break;
      case llvm::Intrinsic::uadd_sat: op = BinOp::UAdd_Sat; break;
      case llvm::Intrinsic::ssub_sat: op = BinOp::SSub_Sat; break;
      case llvm::Intrinsic::usub_sat: op = BinOp::USub_Sat; break;
      case llvm::Intrinsic::sshl_sat: op = BinOp::SShl_Sat; break;
      case llvm::Intrinsic::ushl_sat: op = BinOp::UShl_Sat; break;
      case llvm::Intrinsic::cttz:     op = BinOp::Cttz; break;
      case llvm::Intrinsic::ctlz:     op = BinOp::Ctlz; break;
      case llvm::Intrinsic::umin:     op = BinOp::UMin; break;
      case llvm::Intrinsic::umax:     op = BinOp::UMax; break;
      case llvm::Intrinsic::smin:     op = BinOp::SMin; break;
      case llvm::Intrinsic::smax:     op = BinOp::SMax; break;
      case llvm::Intrinsic::abs:      op = BinOp::Abs; break;
      case llvm::Intrinsic::ucmp:     op = BinOp::UCmp; break;
      case llvm::Intrinsic::scmp:     op = BinOp::SCmp; break;
      case llvm::Intrinsic::clmul:    op = BinOp::Clmul; break;
      case llvm::Intrinsic::pext:     op = BinOp::PExt; break;
      case llvm::Intrinsic::pdep:     op = BinOp::PDep; break;
      case llvm::Intrinsic::umulh:    op = BinOp::UMulH; break;
      case llvm::Intrinsic::smulh:    op = BinOp::SMulH; break;
      default: UNREACHABLE();
      }
      ret = make_unique<BinOp>(*ty, value_name(i), *a, *b, op);
      break;
    }
    case llvm::Intrinsic::bitreverse:
    case llvm::Intrinsic::bswap:
    case llvm::Intrinsic::ctpop:
    case llvm::Intrinsic::arithmetic_fence:
    case llvm::Intrinsic::expect:
    case llvm::Intrinsic::expect_with_probability:
    case llvm::Intrinsic::is_constant:
    case llvm::Intrinsic::riscv_orc_b: {
      PARSE_UNOP();
      handleIntrinsicArgAttrs(i, {&val});
      UnaryOp::Op op;
      switch (i.getIntrinsicID()) {
      case llvm::Intrinsic::bitreverse:  op = UnaryOp::BitReverse; break;
      case llvm::Intrinsic::bswap:       op = UnaryOp::BSwap; break;
      case llvm::Intrinsic::ctpop:       op = UnaryOp::Ctpop; break;
      case llvm::Intrinsic::arithmetic_fence:
      case llvm::Intrinsic::expect:
      case llvm::Intrinsic::expect_with_probability:
        op = UnaryOp::Copy; break;
      case llvm::Intrinsic::is_constant: op = UnaryOp::IsConstant; break;
      case llvm::Intrinsic::riscv_orc_b: op = UnaryOp::OrcB; break;
      default: UNREACHABLE();
      }
      ret = make_unique<UnaryOp>(*ty, value_name(i), *val, op);
      break;
    }
    case llvm::Intrinsic::vector_reduce_add:
    case llvm::Intrinsic::vector_reduce_mul:
    case llvm::Intrinsic::vector_reduce_and:
    case llvm::Intrinsic::vector_reduce_or:
    case llvm::Intrinsic::vector_reduce_xor:
    case llvm::Intrinsic::vector_reduce_smax:
    case llvm::Intrinsic::vector_reduce_smin:
    case llvm::Intrinsic::vector_reduce_umax:
    case llvm::Intrinsic::vector_reduce_umin: {
      PARSE_UNOP();
      handleIntrinsicArgAttrs(i, {&val});
      UnaryReductionOp::Op op;
      switch (i.getIntrinsicID()) {
      case llvm::Intrinsic::vector_reduce_add: op = UnaryReductionOp::Add; break;
      case llvm::Intrinsic::vector_reduce_mul: op = UnaryReductionOp::Mul; break;
      case llvm::Intrinsic::vector_reduce_and: op = UnaryReductionOp::And; break;
      case llvm::Intrinsic::vector_reduce_or:  op = UnaryReductionOp::Or;  break;
      case llvm::Intrinsic::vector_reduce_xor: op = UnaryReductionOp::Xor; break;
      case llvm::Intrinsic::vector_reduce_smax: op = UnaryReductionOp::SMax; break;
      case llvm::Intrinsic::vector_reduce_smin: op = UnaryReductionOp::SMin; break;
      case llvm::Intrinsic::vector_reduce_umax: op = UnaryReductionOp::UMax; break;
      case llvm::Intrinsic::vector_reduce_umin: op = UnaryReductionOp::UMin; break;
      default: UNREACHABLE();
      }
      ret = make_unique<UnaryReductionOp>(*ty, value_name(i), *val, op);
      break;
    }
    case llvm::Intrinsic::vector_reduce_fmin:
    case llvm::Intrinsic::vector_reduce_fmax:
    case llvm::Intrinsic::vector_reduce_fminimum:
    case llvm::Intrinsic::vector_reduce_fmaximum:
    case llvm::Intrinsic::vector_reduce_fminimumnum:
    case llvm::Intrinsic::vector_reduce_fmaximumnum: {
      PARSE_UNOP();
      handleIntrinsicArgAttrs(i, {&val});
      FpUnaryReductionOp::Op op;
      switch (i.getIntrinsicID()) {
      case llvm::Intrinsic::vector_reduce_fmin:     op = FpUnaryReductionOp::FMin; break;
      case llvm::Intrinsic::vector_reduce_fmax:     op = FpUnaryReductionOp::FMax; break;
      case llvm::Intrinsic::vector_reduce_fminimum: op = FpUnaryReductionOp::FMinimum; break;
      case llvm::Intrinsic::vector_reduce_fmaximum: op = FpUnaryReductionOp::FMaximum; break;
      case llvm::Intrinsic::vector_reduce_fminimumnum:
        op = FpUnaryReductionOp::FMinimumnum;
        break;
      case llvm::Intrinsic::vector_reduce_fmaximumnum:
        op = FpUnaryReductionOp::FMaximumnum;
        break;
      default: UNREACHABLE();
      }
      ret = make_unique<FpUnaryReductionOp>(*ty, value_name(i), *val, op,
                                            parse_fmath(i), parse_rounding(i),
                                            parse_exceptions(i));
      break;
    }
    case llvm::Intrinsic::fshl:
    case llvm::Intrinsic::fshr:
    case llvm::Intrinsic::smul_fix:
    case llvm::Intrinsic::umul_fix:
    case llvm::Intrinsic::smul_fix_sat:
    case llvm::Intrinsic::umul_fix_sat:
    case llvm::Intrinsic::objectsize:
    {
      PARSE_TRIOP();
      handleIntrinsicArgAttrs(i, {&a, &b, &c});
      TernaryOp::Op op;
      switch (i.getIntrinsicID()) {
      case llvm::Intrinsic::fshl:         op = TernaryOp::FShl; break;
      case llvm::Intrinsic::fshr:         op = TernaryOp::FShr; break;
      case llvm::Intrinsic::smul_fix:     op = TernaryOp::SMulFix; break;
      case llvm::Intrinsic::umul_fix:     op = TernaryOp::UMulFix; break;
      case llvm::Intrinsic::smul_fix_sat: op = TernaryOp::SMulFixSat; break;
      case llvm::Intrinsic::umul_fix_sat: op = TernaryOp::UMulFixSat; break;
      case llvm::Intrinsic::objectsize:   op = TernaryOp::ObjectSize; break;
      default: UNREACHABLE();
      }
      ret = make_unique<TernaryOp>(*ty, value_name(i), *a, *b, *c, op);
      break;
    }
    case llvm::Intrinsic::fma:
    case llvm::Intrinsic::fmuladd:
    case llvm::Intrinsic::experimental_constrained_fma:
    case llvm::Intrinsic::experimental_constrained_fmuladd:
    {
      PARSE_TRIOP();
      handleIntrinsicArgAttrs(i, {&a, &b, &c});
      FpTernaryOp::Op op;
      switch (i.getIntrinsicID()) {
      case llvm::Intrinsic::fma:
      case llvm::Intrinsic::experimental_constrained_fma:     op = FpTernaryOp::FMA; break;
      case llvm::Intrinsic::fmuladd:
      case llvm::Intrinsic::experimental_constrained_fmuladd: op = FpTernaryOp::MulAdd; break;
      default: UNREACHABLE();
      }
      ret = make_unique<FpTernaryOp>(*ty, value_name(i), *a, *b, *c, op,
                                     parse_fmath(i), parse_rounding(i),
                                     parse_exceptions(i), is_constrained(i));
      break;
    }
    case llvm::Intrinsic::copysign:
    case llvm::Intrinsic::minnum:
    case llvm::Intrinsic::maxnum:
    case llvm::Intrinsic::minimum:
    case llvm::Intrinsic::maximum:
    case llvm::Intrinsic::minimumnum:
    case llvm::Intrinsic::maximumnum:
    case llvm::Intrinsic::experimental_constrained_fadd:
    case llvm::Intrinsic::experimental_constrained_fsub:
    case llvm::Intrinsic::experimental_constrained_fmul:
    case llvm::Intrinsic::experimental_constrained_fdiv:
    case llvm::Intrinsic::experimental_constrained_minnum:
    case llvm::Intrinsic::experimental_constrained_maxnum:
    case llvm::Intrinsic::experimental_constrained_minimum:
    case llvm::Intrinsic::experimental_constrained_maximum:
    {
      PARSE_BINOP();
      handleIntrinsicArgAttrs(i, {&a, &b});
      FpBinOp::Op op;
      switch (i.getIntrinsicID()) {
      case llvm::Intrinsic::copysign:                         op = FpBinOp::CopySign; break;
      case llvm::Intrinsic::minnum:
      case llvm::Intrinsic::experimental_constrained_minnum:  op = FpBinOp::FMinnum; break;
      case llvm::Intrinsic::maxnum:
      case llvm::Intrinsic::experimental_constrained_maxnum:  op = FpBinOp::FMaxnum; break;
      case llvm::Intrinsic::minimum:
      case llvm::Intrinsic::experimental_constrained_minimum: op = FpBinOp::FMinimum; break;
      case llvm::Intrinsic::maximum:
      case llvm::Intrinsic::experimental_constrained_maximum: op = FpBinOp::FMaximum; break;
      case llvm::Intrinsic::minimumnum:                       op = FpBinOp::FMinimumnum; break;
      case llvm::Intrinsic::maximumnum:                       op = FpBinOp::FMaximumnum; break;
      case llvm::Intrinsic::experimental_constrained_fadd:    op = FpBinOp::FAdd; break;
      case llvm::Intrinsic::experimental_constrained_fsub:    op = FpBinOp::FSub; break;
      case llvm::Intrinsic::experimental_constrained_fmul:    op = FpBinOp::FMul; break;
      case llvm::Intrinsic::experimental_constrained_fdiv:    op = FpBinOp::FDiv; break;
      default: UNREACHABLE();
      }
      ret = make_unique<FpBinOp>(*ty, value_name(i), *a, *b, op, parse_fmath(i),
                                 parse_rounding(i), parse_exceptions(i),
                                 is_constrained(i));
      break;
    }
    case llvm::Intrinsic::canonicalize:
    case llvm::Intrinsic::fabs:
    case llvm::Intrinsic::ceil:
    case llvm::Intrinsic::experimental_constrained_ceil:
    case llvm::Intrinsic::floor:
    case llvm::Intrinsic::experimental_constrained_floor:
    case llvm::Intrinsic::rint:
    case llvm::Intrinsic::experimental_constrained_rint:
    case llvm::Intrinsic::nearbyint:
    case llvm::Intrinsic::experimental_constrained_nearbyint:
    case llvm::Intrinsic::round:
    case llvm::Intrinsic::experimental_constrained_round:
    case llvm::Intrinsic::roundeven:
    case llvm::Intrinsic::experimental_constrained_roundeven:
    case llvm::Intrinsic::sqrt:
    case llvm::Intrinsic::experimental_constrained_sqrt:
    case llvm::Intrinsic::trunc:
    case llvm::Intrinsic::experimental_constrained_trunc:
    {
      PARSE_UNOP();
      handleIntrinsicArgAttrs(i, {&val});
      FpUnaryOp::Op op;
      switch (i.getIntrinsicID()) {
      case llvm::Intrinsic::canonicalize:                       op = FpUnaryOp::Canonicalize; break;
      case llvm::Intrinsic::fabs:                               op = FpUnaryOp::FAbs; break;
      case llvm::Intrinsic::ceil:
      case llvm::Intrinsic::experimental_constrained_ceil:      op = FpUnaryOp::Ceil; break;
      case llvm::Intrinsic::floor:
      case llvm::Intrinsic::experimental_constrained_floor:     op = FpUnaryOp::Floor; break;
      case llvm::Intrinsic::rint:
      case llvm::Intrinsic::experimental_constrained_rint:      op = FpUnaryOp::RInt; break;
      case llvm::Intrinsic::nearbyint:
      case llvm::Intrinsic::experimental_constrained_nearbyint: op = FpUnaryOp::NearbyInt; break;
      case llvm::Intrinsic::round:
      case llvm::Intrinsic::experimental_constrained_round:     op = FpUnaryOp::Round; break;
      case llvm::Intrinsic::roundeven:
      case llvm::Intrinsic::experimental_constrained_roundeven: op = FpUnaryOp::RoundEven; break;
      case llvm::Intrinsic::sqrt:
      case llvm::Intrinsic::experimental_constrained_sqrt:      op = FpUnaryOp::Sqrt; break;
      case llvm::Intrinsic::trunc:
      case llvm::Intrinsic::experimental_constrained_trunc:     op = FpUnaryOp::Trunc; break;
      default: UNREACHABLE();
      }
      ret = make_unique<FpUnaryOp>(*ty, value_name(i), *val, op, parse_fmath(i),
                                   parse_rounding(i), parse_exceptions(i),
                                   is_constrained(i));
      break;
    }
    case llvm::Intrinsic::frexp:
    {
      PARSE_UNOP();
      handleIntrinsicArgAttrs(i, {&val});
      FpUnaryOpVerticalZip::Op op;
      switch (i.getIntrinsicID()) {
      case llvm::Intrinsic::frexp: op = FpUnaryOpVerticalZip::FrExp; break;
      default: UNREACHABLE();
      }
      ret = make_unique<FpUnaryOpVerticalZip>(*ty, value_name(i), *val, op);
      break;
    }
    case llvm::Intrinsic::experimental_constrained_sitofp:
    case llvm::Intrinsic::experimental_constrained_uitofp:
    case llvm::Intrinsic::experimental_constrained_fptosi:
    case llvm::Intrinsic::experimental_constrained_fptoui:
    case llvm::Intrinsic::experimental_constrained_fpext:
    case llvm::Intrinsic::fptrunc_round:
    case llvm::Intrinsic::experimental_constrained_fptrunc:
    case llvm::Intrinsic::lrint:
    case llvm::Intrinsic::experimental_constrained_lrint:
    case llvm::Intrinsic::llrint:
    case llvm::Intrinsic::experimental_constrained_llrint:
    case llvm::Intrinsic::lround:
    case llvm::Intrinsic::experimental_constrained_lround:
    case llvm::Intrinsic::llround:
    case llvm::Intrinsic::experimental_constrained_llround:
    case llvm::Intrinsic::fptoui_sat:
    case llvm::Intrinsic::fptosi_sat:
    {
      PARSE_UNOP();
      handleIntrinsicArgAttrs(i, {&val});
      FpConversionOp::Op op;
      switch (i.getIntrinsicID()) {
      case llvm::Intrinsic::experimental_constrained_sitofp:  op = FpConversionOp::SIntToFP; break;
      case llvm::Intrinsic::experimental_constrained_uitofp:  op = FpConversionOp::UIntToFP; break;
      case llvm::Intrinsic::experimental_constrained_fptosi:  op = FpConversionOp::FPToSInt; break;
      case llvm::Intrinsic::experimental_constrained_fptoui:  op = FpConversionOp::FPToUInt; break;
      case llvm::Intrinsic::experimental_constrained_fpext:   op = FpConversionOp::FPExt; break;
      case llvm::Intrinsic::fptrunc_round:
      case llvm::Intrinsic::experimental_constrained_fptrunc: op = FpConversionOp::FPTrunc; break;
      case llvm::Intrinsic::lrint:
      case llvm::Intrinsic::experimental_constrained_lrint:
      case llvm::Intrinsic::llrint:
      case llvm::Intrinsic::experimental_constrained_llrint:  op = FpConversionOp::LRInt; break;
      case llvm::Intrinsic::lround:
      case llvm::Intrinsic::experimental_constrained_lround:
      case llvm::Intrinsic::llround:
      case llvm::Intrinsic::experimental_constrained_llround: op = FpConversionOp::LRound; break;
      case llvm::Intrinsic::fptosi_sat:                       op = FpConversionOp::FPToSInt_Sat; break;
      case llvm::Intrinsic::fptoui_sat:                       op = FpConversionOp::FPToUInt_Sat; break;
      default: UNREACHABLE();
      }
      ret = make_unique<FpConversionOp>(*ty, value_name(i), *val, op,
                                        parse_rounding(i), parse_exceptions(i),
                                        FpConversionOp::None, parse_fmath(i),
                                        is_constrained(i));
      break;
    }
    case llvm::Intrinsic::experimental_constrained_fcmp:
    case llvm::Intrinsic::experimental_constrained_fcmps:
    {
      PARSE_BINOP();
      handleIntrinsicArgAttrs(i, {&a, &b});
      auto *fcmp = cast<llvm::ConstrainedFPCmpIntrinsic>(&i);
      auto cond = parse_fcmp_cond(fcmp->getPredicate());
      ret = make_unique<FCmp>(*ty, value_name(i), cond, *a, *b, FastMathFlags(),
                              parse_exceptions(i), fcmp->isSignaling(),
                              is_constrained(i));
      break;
    }
    case llvm::Intrinsic::is_fpclass:
    {
      PARSE_BINOP();
      handleIntrinsicArgAttrs(i, {&a, &b});
      TestOp::Op op;
      switch (i.getIntrinsicID()) {
      case llvm::Intrinsic::is_fpclass: op = TestOp::Is_FPClass; break;
      default: UNREACHABLE();
      }
      ret = make_unique<TestOp>(*ty, value_name(i), *a, *b, op);
      break;
    }
    case llvm::Intrinsic::lifetime_start:
    case llvm::Intrinsic::lifetime_end:
    {
      PARSE_UNOP();
      handleIntrinsicArgAttrs(i, {&val});
      if (isa<llvm::PoisonValue>(i.getOperand(1)))
        return NOP(i);
      if (i.getIntrinsicID() == llvm::Intrinsic::lifetime_end)
        return make_unique<EndLifetime>(*val);

      vector<llvm::Value*> todo = { i.getOperand(0) };
      unordered_set<llvm::Value*> seen;
      do {
        auto Ptr = todo.back()->stripPointerCasts();
        todo.pop_back();
        if (!seen.emplace(Ptr).second)
          continue;

        if (auto *Sel = dyn_cast<llvm::SelectInst>(Ptr)) {
          todo.emplace_back(Sel->getTrueValue());
          todo.emplace_back(Sel->getFalseValue());
        } else if (auto *Phi = dyn_cast<llvm::PHINode>(Ptr)) {
          for (auto &U : Phi->incoming_values())
            todo.emplace_back(U.get());
        } else if (auto *alloca = dyn_cast<llvm::AllocaInst>(Ptr)) {
          auto it = allocs.find(alloca);
          if (it != allocs.end())
            it->second->markAsInitiallyDead();
        }
      } while (!todo.empty());

      return make_unique<StartLifetime>(*val);
    }
    case llvm::Intrinsic::ptrmask:
    {
      PARSE_BINOP();
      handleIntrinsicArgAttrs(i, {&a, &b});
      ret = make_unique<PtrMask>(*ty, value_name(i), *a, *b);
      break;
    }
    case llvm::Intrinsic::sideeffect: {
      FnAttrs attrs;
      parse_fn_attrs(i, attrs);
      attrs.set(FnAttrs::WillReturn);
      attrs.set(FnAttrs::NoThrow);
      return
        make_unique<FnCall>(Type::voidTy, "", "#sideeffect", std::move(attrs));
    }
    case llvm::Intrinsic::trap: {
      FnAttrs attrs;
      parse_fn_attrs(i, attrs);
      attrs.set(FnAttrs::NoReturn);
      attrs.set(FnAttrs::NoThrow);
      attrs.mem.setCanOnlyWrite(MemoryAccess::Inaccessible);
      return make_unique<FnCall>(Type::voidTy, "", "#trap", std::move(attrs));
    }
    case llvm::Intrinsic::vastart: {
      PARSE_UNOP();
      handleIntrinsicArgAttrs(i, {&val});
      return make_unique<VaStart>(*val);
    }
    case llvm::Intrinsic::vaend: {
      PARSE_UNOP();
      handleIntrinsicArgAttrs(i, {&val});
      return make_unique<VaEnd>(*val);
    }
    case llvm::Intrinsic::vacopy: {
      PARSE_BINOP();
      handleIntrinsicArgAttrs(i, {&a, &b});
      return make_unique<VaCopy>(*a, *b);
    }
    case llvm::Intrinsic::vscale: {
      auto ty = llvm_type2alive(i.getType());
      if (!ty)
        return error(i);
      auto vscale = make_unique<VScaleConst>(*ty, *get_scalable_type());
      auto *val = vscale.get();
      alive_fn->addConstant(std::move(vscale));
      ret = make_unique<UnaryOp>(*ty, value_name(i), *val, UnaryOp::Copy);
      break;
    }
    case llvm::Intrinsic::vector_interleave2:
    case llvm::Intrinsic::vector_interleave3:
    case llvm::Intrinsic::vector_interleave4:
    case llvm::Intrinsic::vector_interleave5:
    case llvm::Intrinsic::vector_interleave6:
    case llvm::Intrinsic::vector_interleave7:
    case llvm::Intrinsic::vector_interleave8:
    case llvm::Intrinsic::vector_deinterleave2:
    case llvm::Intrinsic::vector_deinterleave3:
    case llvm::Intrinsic::vector_deinterleave4:
    case llvm::Intrinsic::vector_deinterleave5:
    case llvm::Intrinsic::vector_deinterleave6:
    case llvm::Intrinsic::vector_deinterleave7:
    case llvm::Intrinsic::vector_deinterleave8: {
      auto id = i.getIntrinsicID();
      unsigned factor = llvm::getInterleaveIntrinsicFactor(id);
      auto op = VectorInterleave::Interleave;
      if (factor == 0) {
        factor = llvm::getDeinterleaveIntrinsicFactor(id);
        op = VectorInterleave::Deinterleave;
      }
      assert(factor >= 2);

      auto ty = llvm_type2alive(i.getType());
      if (!ty)
        return error(i);
      vector<Value*> args;
      for (auto &arg : i.args()) {
        auto *a = get_operand(arg);
        if (!a)
          return error(i);
        args.emplace_back(a);
      }
      for (unsigned idx = 0; idx < args.size(); ++idx)
        handleIntrinsicArgAttrs(i, idx, args[idx]);
      return make_unique<VectorInterleave>(*ty, value_name(i), std::move(args),
                                           factor, op);
    }
    case llvm::Intrinsic::vector_reverse: {
      PARSE_UNOP();
      handleIntrinsicArgAttrs(i, {&val});
      ret = make_unique<ShuffleVector>(*ty, value_name(i), *val, *val,
                                       vector<unsigned>(), true);
      break;
    }
    case llvm::Intrinsic::vector_splice_left:
    case llvm::Intrinsic::vector_splice_right: {
      PARSE_TRIOP();
      handleIntrinsicArgAttrs(i, {&a, &b, &c});
      auto dir = i.getIntrinsicID() == llvm::Intrinsic::vector_splice_left
                   ? VectorSplice::Left : VectorSplice::Right;
      ret = make_unique<VectorSplice>(*ty, value_name(i), *a, *b, *c, dir);
      break;
    }
    case llvm::Intrinsic::vector_extract: {
      PARSE_UNOP();
      handleIntrinsicArgAttrs(i, {&val});
      auto idx = cast<llvm::ConstantInt>(i.getArgOperand(1))->getZExtValue();
      ret = make_unique<VectorExtract>(*ty, value_name(i), *val, idx);
      break;
    }
    case llvm::Intrinsic::vector_insert: {
      PARSE_BINOP();
      handleIntrinsicArgAttrs(i, {&a, &b});
      auto idx = cast<llvm::ConstantInt>(i.getArgOperand(2))->getZExtValue();
      ret = make_unique<VectorInsert>(*ty, value_name(i), *a, *b, idx);
      break;
    }
    case llvm::Intrinsic::get_active_lane_mask: {
      PARSE_BINOP();
      handleIntrinsicArgAttrs(i, {&a, &b});
      ret = make_unique<ActiveLaneMask>(*ty, value_name(i), *a, *b);
      break;
    }
    case llvm::Intrinsic::vp_merge: {
      PARSE_QUADOP();
      handleIntrinsicArgAttrs(i, {&a, &b, &c, &d});
      auto mask = make_unique<VPMask>(a->getType(), value_name(i) + "#mask",
                                      *a, *d, VPMask::PoisonAll);
      ret = make_unique<Select>(*ty, value_name(i), *mask, *b, *c,
                                parse_fmath(i));
      BB->addInstr(std::move(mask));
      break;
    }
    case llvm::Intrinsic::vp_sdiv:
    case llvm::Intrinsic::vp_udiv:
    case llvm::Intrinsic::vp_srem:
    case llvm::Intrinsic::vp_urem: {
      PARSE_QUADOP();
      handleIntrinsicArgAttrs(i, {&a, &b, &c, &d});
      BinOp::Op op;
      switch (i.getIntrinsicID()) {
      case llvm::Intrinsic::vp_sdiv: op = BinOp::SDiv; break;
      case llvm::Intrinsic::vp_udiv: op = BinOp::UDiv; break;
      case llvm::Intrinsic::vp_srem: op = BinOp::SRem; break;
      case llvm::Intrinsic::vp_urem: op = BinOp::URem; break;
      default: UNREACHABLE();
      }
      // BinOp divides every lane, so give disabled lanes a divisor of 1 to avoid
      // UB; the final select makes their result poison.
      auto &one = *get_operand(llvm::ConstantInt::get(i.getType(), 1));
      auto mask = make_unique<VPMask>(c->getType(), value_name(i) + "#mask",
                                      *c, *d, VPMask::PoisonEnabled);
      auto fr = make_unique<Freeze>(c->getType(), value_name(i) + "#fr", *mask);
      auto rhs = make_unique<Select>(*ty, value_name(i) + "#rhs", *fr, *b,
                                     one);
      // For i1, 1 is also -1 and INT_MIN, so signed division by 1 can overflow.
      // Avoid that by dividing 0 in disabled lanes.
      unique_ptr<Instr> lhs;
      if (i.getType()->getScalarSizeInBits() == 1) {
        auto &zero = *get_operand(llvm::Constant::getNullValue(i.getType()));
        lhs = make_unique<Select>(*ty, value_name(i) + "#lhs", *fr, *a, zero);
        a = lhs.get();
      }
      auto div = make_unique<BinOp>(*ty, value_name(i) + "#div", *a, *rhs, op);
      ret = make_unique<Select>(*ty, value_name(i), *fr, *div,
                                *get_poison(*ty));
      BB->addInstr(std::move(mask));
      BB->addInstr(std::move(fr));
      BB->addInstr(std::move(rhs));
      if (lhs)
        BB->addInstr(std::move(lhs));
      BB->addInstr(std::move(div));
      break;
    }

    // do nothing intrinsics
    case llvm::Intrinsic::dbg_declare:
    case llvm::Intrinsic::dbg_label:
    case llvm::Intrinsic::dbg_value:
    case llvm::Intrinsic::donothing:
    case llvm::Intrinsic::fake_use:
    case llvm::Intrinsic::instrprof_increment:
    case llvm::Intrinsic::instrprof_increment_step:
    case llvm::Intrinsic::instrprof_value_profile:
    case llvm::Intrinsic::prefetch:
      return NOP(i);

      // Intel X86 intrinsics
#define PROCESS(NAME, A, B, C, D, E, F) case llvm::Intrinsic::NAME:
#include "ir/x86_intrinsics_binop.inc"
#undef PROCESS
      {
        PARSE_BINOP();
        handleIntrinsicArgAttrs(i, {&a, &b});
        X86IntrinBinOp::Op op;
        switch (i.getIntrinsicID()) {
#define PROCESS(NAME, A, B, C, D, E, F)                                        \
  case llvm::Intrinsic::NAME:                                                  \
    op = X86IntrinBinOp::NAME;                                                 \
    break;
#include "ir/x86_intrinsics_binop.inc"
#undef PROCESS
        default:
          UNREACHABLE();
        }
        return make_unique<X86IntrinBinOp>(*ty, value_name(i), *a, *b, op);
      }

#define PROCESS(NAME, A, B, C, D, E, F, G, H) case llvm::Intrinsic::NAME:
#include "ir/x86_intrinsics_terop.inc"
#undef PROCESS
      {
        PARSE_TRIOP();
        handleIntrinsicArgAttrs(i, {&a, &b, &c});
        X86IntrinTerOp::Op op;
        switch (i.getIntrinsicID()) {
#define PROCESS(NAME, A, B, C, D, E, F, G, H)                                  \
  case llvm::Intrinsic::NAME:                                                  \
    op = X86IntrinTerOp::NAME;                                                 \
    break;
#include "ir/x86_intrinsics_terop.inc"
#undef PROCESS
        default:
          UNREACHABLE();
        }
        return make_unique<X86IntrinTerOp>(*ty, value_name(i), *a, *b, *c, op);
      }

#define PROCESS(NAME) case llvm::Intrinsic::NAME:
#include "ir/x86_intrinsics_quadop.inc"
#undef PROCESS
      {
        PARSE_QUADOP();
        handleIntrinsicArgAttrs(i, {&a, &b, &c, &d});
        X86IntrinQuadOp::Op op;
        switch (i.getIntrinsicID()) {
#define PROCESS(NAME)                                                          \
  case llvm::Intrinsic::NAME:                                                  \
    op = X86IntrinQuadOp::NAME;                                                \
    break;
#include "ir/x86_intrinsics_quadop.inc"
#undef PROCESS
        default:
          UNREACHABLE();
        }
        return
          make_unique<X86IntrinQuadOp>(*ty, value_name(i), *a, *b, *c, *d, op);
      }

    default:
      break;
    }
    if (ret) {
      FnAttrs attrs;
      parse_fn_attrs(i, attrs);
      if (i.hasRetAttr(llvm::Attribute::Range)) {
        auto &ptr = *ret;
        BB->addInstr(std::move(ret));
        ret =
            handleRangeAttrNoInsert(i.getRetAttr(llvm::Attribute::Range), ptr);
      }
      add_identifier(i, *ret.get());
      if (attrs.has(FnAttrs::NoUndef)) {
        auto &ptr = *ret;
        BB->addInstr(std::move(ret));
        return make_unique<Assume>(ptr, Assume::WellDefined);
      }
      return ret;
    }
    return visitCallInst(i, true);
  }

  RetTy visitExtractElementInst(llvm::ExtractElementInst &i) {
    PARSE_BINOP();
    return make_unique<ExtractElement>(*ty, value_name(i), *a, *b);
  }

  RetTy visitInsertElementInst(llvm::InsertElementInst &i) {
    PARSE_TRIOP();
    return make_unique<InsertElement>(*ty, value_name(i), *a, *b, *c);
  }

  RetTy visitShuffleVectorInst(llvm::ShuffleVectorInst &i) {
    PARSE_BINOP();
    auto sm = i.getShuffleMask();
    vector<unsigned> mask(sm.begin(), sm.end());
    return
      make_unique<ShuffleVector>(*ty, value_name(i), *a, *b, std::move(mask));
  }

  RetTy visitVAArg(llvm::VAArgInst &i) {
    PARSE_UNOP();
    return make_unique<VaArg>(*ty, value_name(i), *val);
  }

  RetTy visitInstruction(llvm::Instruction &i) { return error(i); }

  template <typename RetType = RetTy>
  RetType error(llvm::Instruction &i) {
    if (hit_limits)
      return {};
    stringstream ss;
    ss << i;

    *out << "ERROR: Unsupported instruction: "
         << string_view(std::move(ss).str()).substr(0, 80) << '\n';
    return {};
  }

  RetTy errorAttr(const llvm::Attribute &attr) {
    *out << "ERROR: Unsupported attribute: " << attr.getAsString() << '\n';
    return {};
  }

  bool handleMetadata(Function &Fn, llvm::Instruction &llvm_i, Instr *i) {
    llvm::SmallVector<pair<unsigned, llvm::MDNode*>, 8> MDs;
    llvm_i.getAllMetadataOtherThanDebugLoc(MDs);

    for (auto &[ID, Node] : MDs) {
      switch (ID) {
      case LLVMContext::MD_align:
      case LLVMContext::MD_nonnull:
      case LLVMContext::MD_range:
      {
        vector<Value*> args;
        for (auto &Op : Node->operands()) {
          args.emplace_back(get_operand(
            llvm::mdconst::extract<llvm::ConstantInt>(Op)));
        }

        AssumeVal::Kind op;
        const char *str = nullptr;
        switch (ID) {
        case LLVMContext::MD_align:
          op = AssumeVal::Align;
          str = "_align";
          break;
        case LLVMContext::MD_nonnull:
          op = AssumeVal::NonNull;
          str = "_nonnull";
        break;
        case LLVMContext::MD_range:
          op = AssumeVal::Range;
          str = "_range";
          break;
        default:
          UNREACHABLE();
        }

        auto assume
          = make_unique<AssumeVal>(i->getType(), i->getName() + str, *i,
                                   std::move(args), op);
        replace_identifier(llvm_i, *assume);
        i = assume.get();
        BB->addInstr(std::move(assume));
        break;
      }

      // these need to go last
      case LLVMContext::MD_noundef:
      case LLVMContext::MD_dereferenceable:
      case LLVMContext::MD_dereferenceable_or_null:
        break;

      case LLVMContext::MD_callees: {
        auto *fn_call = dynamic_cast<FnCall*>(i);
        assert(fn_call);
        auto &i1_type = *get_int_type(1);
        Value *last_value = nullptr;

        for (auto &Op : Node->operands()) {
          auto fn = llvm::mdconst::dyn_extract_or_null<llvm::Function>(Op);
          if (!fn)
            continue;

          auto *callee = get_operand(fn);
          if (!callee) {
            *out << "ERROR: Unsupported !callee metadata\n";
            return false;
          }

          auto icmp = make_unique<ICmp>(i1_type,
                                        "%#cmp#" + to_string(metadata_idx),
                                        ICmp::EQ, *fn_call->getFnPtr(),
                                        *callee);
          auto *icmp_ptr = icmp.get();
          BB->addInstrAt(std::move(icmp), fn_call, true);

          if (last_value) {
            auto or_i
              = make_unique<BinOp>(i1_type,
                                   "%#or#" + to_string(metadata_idx),
                                   *last_value, *icmp_ptr, BinOp::Or);
            last_value = or_i.get();
            BB->addInstrAt(std::move(or_i), fn_call, true);
          } else {
            last_value = icmp_ptr;
          }
          ++metadata_idx;
        }
        auto val = last_value ? last_value : make_intconst(0, 1);
        BB->addInstrAt(make_unique<Assume>(*val, Assume::AndNonPoison),
                       fn_call, true);
        break;
      }

      // non-relevant for correctness
      case LLVMContext::MD_loop:
      case LLVMContext::MD_nosanitize:
      case LLVMContext::MD_prof:
      case LLVMContext::MD_unpredictable:
        break;

      default:
        // non-relevant for correctness
        if (ID == Node->getContext().getMDKindID("irce.loop.clone"))
          break;

        // For the target, dropping metadata is fine as metadata will never turn
        // a incorrect function into a correct one.
        if (!IsSrc)
          break;
        *out << "ERROR: Unsupported metadata: " << ID << '\n';
        return false;
      }
    }

    auto get_md = [&](unsigned id) -> llvm::MDNode* {
      for (auto &[node_id, node] : MDs) {
        if (id == node_id)
          return node;
      }
      return nullptr;
    };

    // these produce UB, so need to go after the value transformers above
    if (get_md(LLVMContext::MD_noundef))
      BB->addInstr(make_unique<Assume>(*i, Assume::WellDefined));

    if (auto *Node = get_md(LLVMContext::MD_dereferenceable)) {
      auto kind = Assume::Dereferenceable;
      auto bytes = get_operand(
        llvm::mdconst::extract<llvm::ConstantInt>(Node->getOperand(0)));
      BB->addInstr(make_unique<Assume>(vector<Value*>{i, bytes}, kind));
    }

    if (auto *Node = get_md(LLVMContext::MD_dereferenceable_or_null)) {
      auto kind = Assume::DereferenceableOrNull;
      auto bytes = get_operand(
        llvm::mdconst::extract<llvm::ConstantInt>(Node->getOperand(0)));
      BB->addInstr(make_unique<Assume>(vector<Value*>{i, bytes}, kind));
    }

    return true;
  }

  bool handleOpBundles(llvm::Instruction &llvm_i, Instr *i) {
    auto *call = dyn_cast<llvm::CallBase>(&llvm_i);
    if (!call)
      return true;

    for (auto &bundle0 : call->bundle_op_infos()) {
      auto bundle = call->operandBundleFromBundleOpInfo(bundle0);
      if (bundle.getTagName() == "clang.arc.attachedcall") {
        assert(bundle.Inputs.size() == 1);
        auto *fn = dyn_cast<llvm::Function>(bundle.Inputs[0].get());
        auto ty = llvm_type2alive(fn->getReturnType());
        if (!ty)
          return error<bool>(llvm_i);

        FnAttrs attrs;
        parse_fn_decl_attrs(fn, attrs);

        auto call
          = make_unique<FnCall>(*ty, i->getName() + "#arc",
                                '@' + fn->getName().str(), std::move(attrs));

        if (fn->isIntrinsic())
          call->setApproximated(true);

        BB->addInstr(std::move(call));
      }
    }

    return true;
  }

  unique_ptr<Instr>
  handleRangeAttrNoInsert(const llvm::Attribute &attr, Value &val,
                          bool is_welldefined = false) {
    auto &CR = attr.getValueAsConstantRange();
    vector<Value*> bounds{ make_intconst(CR.getLower()),
                           make_intconst(CR.getUpper()) };
    string name = "%#range_" + to_string(range_idx++) + "_" + val.getName();
    return
      make_unique<AssumeVal>(val.getType(), std::move(name), val,
                             std::move(bounds), AssumeVal::Range,
                             is_welldefined);
  }

  Value* handleRangeAttr(const llvm::Attribute &attr, Value &val,
                         bool is_welldefined = false) {
    auto assume = handleRangeAttrNoInsert(attr, val, is_welldefined);
    auto ret = assume.get();
    BB->addInstr(std::move(assume));
    return ret;
  }

  // The alignment of a byval argument is that of its type, unless there's an
  // explicit align attribute. Must be called after handling all the attributes
  // of the parameter (from both the call site & the function declaration).
  void setDefaultByValAlign(ParamAttrs &attrs, llvm::Type *byval_ty) {
    if (!byval_ty || attrs.has(ParamAttrs::Align))
      return;
    attrs.set(ParamAttrs::Align);
    attrs.align = DL().getABITypeAlign(byval_ty).value();
  }

  // If is_callsite is true, encode attributes at call sites' params
  // Otherwise, encode attributes at function definition's arguments
  // TODO: Once attributes at a call site are fully supported, we should
  // remove is_callsite flag
  bool handleParamAttrs(const llvm::AttributeSet &aset, ParamAttrs &attrs,
                        Value **val, bool is_callsite) {
    bool precise = true;
    for (const llvm::Attribute &llvmattr : aset) {
      // String attributes have no enum kind, so skip them. Every other kind
      // must reach the switch, including the constant range ones (range and
      // initializes).
      if (llvmattr.isStringAttribute())
        continue;

      switch (llvmattr.getKindAsEnum()) {
      case llvm::Attribute::InReg:
        attrs.set(ParamAttrs::InReg);
        break;

      case llvm::Attribute::SExt:
        attrs.set(ParamAttrs::SignExt);
        break;

      case llvm::Attribute::ZExt:
        attrs.set(ParamAttrs::ZeroExt);
        break;

      case llvm::Attribute::ByVal: {
        attrs.set(ParamAttrs::ByVal);
        auto ty = aset.getByValType();
        auto asz = DL().getTypeAllocSize(ty);
        attrs.blockSize = max(attrs.blockSize, asz.getFixedValue());
        // the alignment is set by setDefaultByValAlign() if not explicit
        break;
      }

      case llvm::Attribute::NonNull:
        attrs.set(ParamAttrs::NonNull);
        break;

      case llvm::Attribute::Captures:
        if (capturesNothing(llvmattr.getCaptureInfo()))
          attrs.set(ParamAttrs::NoCapture);
        else
          errorAttr(llvmattr); // TODO: support other captures
        break;

      case llvm::Attribute::ReadOnly:
        attrs.set(ParamAttrs::NoWrite);
        break;

      case llvm::Attribute::WriteOnly:
        attrs.set(ParamAttrs::NoRead);
        break;

      case llvm::Attribute::ReadNone:
        // TODO: can this pointer be freed?
        attrs.set(ParamAttrs::NoRead);
        attrs.set(ParamAttrs::NoWrite);
        break;

      case llvm::Attribute::Dereferenceable:
        attrs.set(ParamAttrs::Dereferenceable);
        attrs.derefBytes = max(attrs.derefBytes,
                               llvmattr.getDereferenceableBytes());
        break;

      case llvm::Attribute::DereferenceableOrNull:
        attrs.set(ParamAttrs::DereferenceableOrNull);
        attrs.derefOrNullBytes = max(attrs.derefOrNullBytes,
                                     llvmattr.getDereferenceableOrNullBytes());
        break;

      case llvm::Attribute::Writable:
        attrs.set(ParamAttrs::Writable);
        break;

      case llvm::Attribute::Alignment:
        attrs.set(ParamAttrs::Align);
        attrs.align = max(attrs.align, llvmattr.getAlignment()->value());
        break;

      case llvm::Attribute::NoUndef:
        attrs.set(ParamAttrs::NoUndef);
        break;

      case llvm::Attribute::Range:
        if (val)
          *val = handleRangeAttr(llvmattr, **val,
                                 aset.hasAttribute(llvm::Attribute::NoUndef));
        break;

      case llvm::Attribute::NoFPClass:
        attrs.set(ParamAttrs::NoFPClass);
        attrs.nofpclass = (uint16_t)llvmattr.getNoFPClass();
        break;

      case llvm::Attribute::Returned:
        attrs.set(ParamAttrs::Returned);
        break;

      case llvm::Attribute::AllocatedPointer:
        attrs.set(ParamAttrs::AllocPtr);
        break;

      case llvm::Attribute::AllocAlign:
        attrs.set(ParamAttrs::AllocAlign);
        break;

      case llvm::Attribute::DeadOnUnwind:
        attrs.set(ParamAttrs::DeadOnUnwind);
        break;

      case llvm::Attribute::DeadOnReturn: {
        attrs.set(ParamAttrs::DeadOnReturn);
        const auto &info = llvmattr.getDeadOnReturnInfo();
        if (!info.coversAllReachableMemory())
          attrs.deadOnReturnBytes = info.getNumberOfDeadBytes();
        break;
      }

      case llvm::Attribute::Initializes:
        for (auto &CR : llvmattr.getInitializes()) {
          auto l = CR.getLower().tryZExtValue();
          auto h = CR.getUpper().tryZExtValue();
          if (!l || !h) {
            errorAttr(llvmattr);
            return false;
          }
          attrs.initializes.emplace_back(*l, *h);
        }
        ranges::sort(attrs.initializes);
        break;

      case llvm::Attribute::NoFree:
        attrs.set(ParamAttrs::NoFree);
        break;

      case llvm::Attribute::NoFreeObj:
        attrs.set(ParamAttrs::NoFreeObj);
        break;

      default:
        // If it is call site, it should be added at approximation list
        if (!is_callsite)
          errorAttr(llvmattr);
        precise = false;
      }
    }
    return precise;
  }

  static void handleRetAttrs(const llvm::AttributeSet &aset, FnAttrs &attrs) {
    for (const llvm::Attribute &llvmattr : aset) {
      if (!llvmattr.isEnumAttribute() && !llvmattr.isIntAttribute() &&
          !llvmattr.isTypeAttribute())
        continue;

      switch (llvmattr.getKindAsEnum()) {
      case llvm::Attribute::SExt: attrs.set(FnAttrs::SignExt); break;
      case llvm::Attribute::ZExt: attrs.set(FnAttrs::ZeroExt); break;
      case llvm::Attribute::NoAlias: attrs.set(FnAttrs::NoAlias); break;
      case llvm::Attribute::NonNull: attrs.set(FnAttrs::NonNull); break;
      case llvm::Attribute::NoUndef: attrs.set(FnAttrs::NoUndef); break;

      case llvm::Attribute::Dereferenceable:
        attrs.set(FnAttrs::Dereferenceable);
        attrs.derefBytes = max(attrs.derefBytes,
                              llvmattr.getDereferenceableBytes());
        break;
      case llvm::Attribute::DereferenceableOrNull:
        attrs.set(FnAttrs::DereferenceableOrNull);
        attrs.derefOrNullBytes = max(attrs.derefOrNullBytes,
                                     llvmattr.getDereferenceableOrNullBytes());
        break;

      case llvm::Attribute::Alignment:
        attrs.set(FnAttrs::Align);
        attrs.align = max(attrs.align, llvmattr.getAlignment()->value());
        break;

      case llvm::Attribute::NoFPClass:
        attrs.set(FnAttrs::NoFPClass);
        attrs.nofpclass = (uint16_t)llvmattr.getNoFPClass();
        break;

      default: break;
      }
    }
  }

  static FPDenormalAttrs::Type parse_fp_denormal(llvm::DenormalMode::DenormalModeKind mode) {
    switch (mode) {
    case llvm::DenormalMode::IEEE:
      return FPDenormalAttrs::IEEE;
    case llvm::DenormalMode::PositiveZero:
      return FPDenormalAttrs::PositiveZero;
    case llvm::DenormalMode::PreserveSign:
      return FPDenormalAttrs::PreserveSign;
    case llvm::DenormalMode::Dynamic:
      return FPDenormalAttrs::Dynamic;
    default:
      UNREACHABLE();
    }
  }

  static FPDenormalAttrs parse_fp_denormal(llvm::DenormalMode mode) {
    return {
      .input = parse_fp_denormal(mode.Input),
      .output = parse_fp_denormal(mode.Output),
    };
  }

  static void handleFnAttrs(const llvm::AttributeSet &aset, FnAttrs &attrs,
                            const llvm::Type *ret_ty) {
    for (const llvm::Attribute &llvmattr : aset) {
      if (llvmattr.isStringAttribute()) {
        auto str = llvmattr.getKindAsString();
        auto val = llvmattr.getValueAsString();
        if (str == "alloc-family") {
          attrs.allocfamily = val;
        }
      }

      if (!llvmattr.isEnumAttribute() && !llvmattr.isIntAttribute() &&
          !llvmattr.isTypeAttribute())
        continue;

      switch (llvmattr.getKindAsEnum()) {
      case llvm::Attribute::NoFree:
        attrs.set(FnAttrs::NoFree);
        break;

      case llvm::Attribute::AllocSize: {
        // TODO: support functions that return a pointer within an aggregate,
        // e.g., __size_returning_new
        if (!ret_ty->isPointerTy())
          break;
        attrs.set(FnAttrs::AllocSize);
        auto args = llvmattr.getAllocSizeArgs();
        attrs.allocsize_0 = args.first;
        if (args.second)
          attrs.allocsize_1 = *args.second;
        break;
      }
      case llvm::Attribute::DenormalFPEnv: {
        auto fp_env = llvmattr.getDenormalFPEnv();
        attrs.setFPDenormal(parse_fp_denormal(fp_env.DefaultMode));
        if (fp_env.F32Mode != fp_env.DefaultMode)
          attrs.setFPDenormal(parse_fp_denormal(fp_env.F32Mode), 32);
        break;
      }
      case llvm::Attribute::AllocKind: {
        auto kind = llvmattr.getAllocKind();
        if ((kind & llvm::AllocFnKind::Alloc) != llvm::AllocFnKind::Unknown)
          attrs.add(AllocKind::Alloc);
        if ((kind & llvm::AllocFnKind::Realloc) != llvm::AllocFnKind::Unknown)
          attrs.add(AllocKind::Realloc);
        if ((kind & llvm::AllocFnKind::Free) != llvm::AllocFnKind::Unknown)
          attrs.add(AllocKind::Free);
        if ((kind & llvm::AllocFnKind::Uninitialized)
              != llvm::AllocFnKind::Unknown)
          attrs.add(AllocKind::Uninitialized);
        if ((kind & llvm::AllocFnKind::Zeroed) != llvm::AllocFnKind::Unknown)
          attrs.add(AllocKind::Zeroed);
        if ((kind & llvm::AllocFnKind::Aligned) != llvm::AllocFnKind::Unknown)
          attrs.add(AllocKind::Aligned);
        break;
      }
      case llvm::Attribute::NoReturn:
        attrs.set(FnAttrs::NoReturn);
        break;

      case llvm::Attribute::WillReturn:
        attrs.set(FnAttrs::WillReturn);
        break;

      case llvm::Attribute::NullPointerIsValid:
        attrs.set(FnAttrs::NullPointerIsValid);
        break;

      case llvm::Attribute::VScaleRange:
        attrs.vscaleMin = llvmattr.getVScaleRangeMin();
        attrs.vscaleMax = llvmattr.getVScaleRangeMax().value_or(0);
        break;

      default:
        break;
      }
    }
  }

  static MemoryAccess handleMemAttrs(const llvm::MemoryEffects &e) {
    MemoryAccess attrs;
    attrs.setNoAccess();

    array<pair<llvm::IRMemLocation, MemoryAccess::AccessType>, 5> tys
    {
      make_pair(llvm::IRMemLocation::ArgMem,          MemoryAccess::Args),
      make_pair(llvm::IRMemLocation::InaccessibleMem,
                MemoryAccess::Inaccessible),
      make_pair(llvm::IRMemLocation::Other,           MemoryAccess::Other),
      make_pair(llvm::IRMemLocation::Other,           MemoryAccess::Globals),
      make_pair(llvm::IRMemLocation::Other,           MemoryAccess::Errno),
    };

    for (auto &[ef, ty] : tys) {
      auto modref = e.getModRef(ef);
      if (isModSet(modref))
        attrs.setCanAlsoWrite(ty);
      if (isRefSet(modref))
        attrs.setCanAlsoRead(ty);
    }
    return attrs;
  }

  static void parse_fn_decl_attrs(const llvm::Function *fn, FnAttrs &attrs) {
    llvm::AttributeList attrs_fndef = fn->getAttributes();
    auto ret = llvm::AttributeList::ReturnIndex;
    auto fnidx = llvm::AttributeList::FunctionIndex;
    handleRetAttrs(attrs_fndef.getAttributes(ret), attrs);
    handleFnAttrs(attrs_fndef.getAttributes(fnidx), attrs, fn->getReturnType());
    attrs.mem.setFullAccess();
    attrs.mem &= handleMemAttrs(fn->getMemoryEffects());
    attrs.inferImpliedAttributes();
  }

  static void parse_fn_attrs(const llvm::CallInst &i, FnAttrs &attrs) {
    attrs.mem.setFullAccess();

    if (auto fn = i.getCalledFunction())
      parse_fn_decl_attrs(fn, attrs);

    llvm::AttributeList attrs_callsite = i.getAttributes();
    auto ret = llvm::AttributeList::ReturnIndex;
    auto fnidx = llvm::AttributeList::FunctionIndex;
    handleRetAttrs(attrs_callsite.getAttributes(ret), attrs);
    handleFnAttrs(attrs_callsite.getAttributes(fnidx), attrs, i.getType());
    attrs.mem &= handleMemAttrs(i.getMemoryEffects());
    attrs.inferImpliedAttributes();
  }

  bool register_fn_decl(llvm::Function *fn, vector<Value*> *args) {
    Function::FnDecl decl;
    decl.name       = '@' + fn->getName().str();
    decl.is_varargs = fn->isVarArg();
    if (!(decl.output = llvm_type2alive(fn->getReturnType())))
      return false;

    parse_fn_decl_attrs(fn, decl.attrs);

    const auto &attrs_fndef = fn->getAttributes();
    for (uint64_t idx = 0, nargs = fn->arg_size(); idx < nargs; ++idx) {
      auto ty = llvm_type2alive(fn->getArg(idx)->getType());
      if (!ty)
        return false;

      unsigned attr_argidx = llvm::AttributeList::FirstArgIndex + idx;
      auto **arg = args ? &args->at(idx) : nullptr;
      ParamAttrs pattr;
      handleParamAttrs(attrs_fndef.getAttributes(attr_argidx), pattr, arg,
                       true);
      setDefaultByValAlign(pattr, fn->getParamByValType(idx));
      decl.inputs.emplace_back(ty, std::move(pattr));
    }
    alive_fn->addFnDecl(std::move(decl));
    return true;
  }


  // <vscale x 1 x i1>, for the instructions that need to know vscale
  VectorType* get_scalable_type() const {
    auto *i1 = llvm::Type::getInt1Ty(f.getContext());
    return static_cast<VectorType*>(
      llvm_type2alive(llvm::ScalableVectorType::get(i1, 1)));
  }

  bool dependsOnVScale() const {
    if (f.getReturnType()->isScalableTy() ||
        ranges::any_of(f.args(),
                       [](auto &a) { return a.getType()->isScalableTy(); }))
      return true;

    for (auto &bb : f) {
      for (auto &i : bb) {
        if (i.getType()->isScalableTy() ||
            ranges::any_of(i.operand_values(), [](auto *op) {
              return op->getType()->isScalableTy(); }))
          return true;

        if (auto *gep = dyn_cast<llvm::GetElementPtrInst>(&i))
          if (gep->getSourceElementType()->isScalableTy())
            return true;

        if (auto *call = dyn_cast<llvm::IntrinsicInst>(&i))
          if (call->getIntrinsicID() == llvm::Intrinsic::vscale)
            return true;
      }
    }
    return false;
  }

  optional<Function> run() {
    hit_limits = false;
    constexpr_idx = 0;
    copy_idx = 0;
    alignopbundle_idx = 0;
    metadata_idx = 0;
    range_idx = 0;

    if (DL().getPointerSizeInBits() > 64) {
      *out << "ERROR: Unsupported pointer size: " << DL().getPointerSizeInBits()
           << " bits\n";
      return {};
    }

    // don't even bother if number of BBs or instructions is huge..
    if (distance(f.begin(), f.end()) > 5000 ||
        f.getInstructionCount() > 10000) {
      *out << "ERROR: Function is too large\n";
      return {};
    }

    // The vscales to check may be limited through the command line
    if (auto attr = f.getFnAttribute(llvm::Attribute::VScaleRange);
        attr.isValid() && dependsOnVScale()) {
      auto max = attr.getVScaleRangeMax();
      if ((config::max_vscale &&
           config::max_vscale < attr.getVScaleRangeMin()) ||
          (max && config::min_vscale > *max)) {
        *out << "ERROR: Unsupported vscale_range: doesn't include vscale="
             << config::min_vscale;
        if (config::min_vscale != config::max_vscale)
          *out << ".." << config::max_vscale;
        *out << '\n';
        return {};
      }
    }

    auto type = llvm_type2alive(f.getReturnType());
    if (!type)
      return {};

    // LangRef: the set of extra NaN payloads is empty on x86 and ARM
    auto &triple = f.getParent()->getTargetTriple();
    bool has_target_nans = !triple.isX86() && !triple.isARM() &&
                           !triple.isThumb() && !triple.isAArch64();

    Function Fn(*type, f.getName().str(), 8 * DL().getPointerSize(),
                DL().getIndexSizeInBits(0), DL().isLittleEndian(),
                f.isVarArg(), has_target_nans);
    reset_state(Fn);

    alive_fn = &Fn;
    BB = &Fn.getBB("#init", true);

    auto &attrs = Fn.getFnAttrs();
    vector<ParamAttrs> param_attrs;
    llvm::AttributeList attrlist = f.getAttributes();

    for (unsigned idx = 0; idx < f.arg_size(); ++idx) {
      llvm::Argument &arg = *f.getArg(idx);
      llvm::AttributeSet argattr =
          attrlist.getAttributes(llvm::AttributeList::FirstArgIndex + idx);

      auto ty = llvm_type2alive(arg.getType());
      if (!ty)
        return {};
      ParamAttrs attrs;
      auto val = make_unique<Input>(*ty, value_name(arg));
      Value *newval = val.get();

      if (!handleParamAttrs(argattr, attrs, &newval, false))
        return {};
      setDefaultByValAlign(attrs, argattr.getByValType());
      val->setAttributes(std::move(attrs));
      add_identifier(arg, *newval);

      if (arg.hasReturnedAttr()) {
        // Cache this to avoid linear lookup at return
        assert(Fn.getReturnedInput() == nullptr);
        Fn.setReturnedInput(newval);
      }
      Fn.addInput(std::move(val));
    }
    {
      vector<Value*> args;
      for (auto &in : Fn.getInputs()) {
        args.emplace_back(const_cast<Value*>(&in));
      }
      vector<ParamAttrs> param_attrs;
      (void)llvm_implict_attrs(f, TLI, attrs, param_attrs, args);

      // merge param attrs computed above
      unsigned idx = 0;
      for (auto *in : args) {
        if (idx == param_attrs.size())
          break;
        static_cast<Input*>(in)->merge(param_attrs[idx++]);
      }
    }
    const auto &ridx = llvm::AttributeList::ReturnIndex;
    const auto &fnidx = llvm::AttributeList::FunctionIndex;
    handleRetAttrs(attrlist.getAttributes(ridx), attrs);
    handleFnAttrs(attrlist.getAttributes(fnidx), attrs, f.getReturnType());
    attrs.mem = handleMemAttrs(f.getMemoryEffects());
    attrs.inferImpliedAttributes();

    // create all BBs upfront in topological order
    vector<pair<BasicBlock*, llvm::BasicBlock*>> sorted_bbs;
    {
      edgesTy edges;
      vector<llvm::BasicBlock*> bbs;
      unordered_map<llvm::BasicBlock*, unsigned> bb_map;

      auto bb_num = [&](llvm::BasicBlock *bb) {
        auto [I, inserted] = bb_map.emplace(bb, bbs.size());
        if (inserted) {
          bbs.emplace_back(bb);
          edges.emplace_back();
        }
        return I->second;
      };

      for (auto &bb : f) {
        auto n = bb_num(&bb);
        for (auto *dst : llvm::successors(&bb)) {
          auto n_dst = bb_num(dst);
          edges[n].emplace(n_dst);
        }
      }

      for (auto v : top_sort(edges)) {
        sorted_bbs.emplace_back(&Fn.getBB(value_name(*bbs[v])), bbs[v]);
      }
    }

    for (auto &[alive_bb, llvm_bb] : sorted_bbs) {
      BB = alive_bb;
      for (auto &i : *llvm_bb) {
        if (auto I = visit(i)) {
          auto alive_i = I.get();
          BB->addInstr(std::move(I));

          if (!alive_i->isVoid()) {
            add_identifier(i, *alive_i);
          } else if (auto *ptr = static_cast<Instr*>(get_identifier(i))) {
            alive_i = ptr;
          }

          if (i.hasMetadataOtherThanDebugLoc() &&
              !handleMetadata(Fn, i, alive_i))
            return {};

          if (!handleOpBundles(i, alive_i))
            return {};
        } else
          return {};
      }
    }

    // patch phi nodes for recursive defs
    for (auto &[phi, i] : todo_phis) {
      insert_constexpr_before = phi;
      BB = const_cast<BasicBlock*>(&Fn.bbOf(*phi));
      for (unsigned idx = 0, e = i->getNumIncomingValues(); idx != e; ++idx) {
        if (auto op = get_operand(i->getIncomingValue(idx))) {
          phi->addValue(*op, value_name(*i->getIncomingBlock(idx)));
        } else {
          error(*i);
          return {};
        }
      }
    }

    auto getGlobalVariable =
      [this](const string_view name) -> llvm::GlobalVariable* {
      auto M = f.getParent();
      // If name is a numeric value, the result should be manually found
      const char *chrs = name.data();
      char *end_ptr;
      auto numeric_id = strtoul(chrs, &end_ptr, 10);
      if (end_ptr != name.end())
        return M->getGlobalVariable(name, true);
      else {
        auto itr = M->global_begin(), end = M->global_end();
        for (; itr != end; ++itr) {
          if (itr->hasName())
            continue;
          if (!numeric_id)
            return &(*itr);
          numeric_id--;
        }
        return nullptr;
      }
    };

    // If there is a global variable with initializer, put them at init block.
    auto &entry_name = Fn.getBB(1).getName();
    BB = &Fn.getBB("#init", true);
    insert_constexpr_before = nullptr;

    map<string, unique_ptr<Store>> stores;
    auto gen_initializer = [&](GlobalVariable *GV) {
      auto gv = getGlobalVariable(string_view(GV->getName()).substr(1));
      if (!gv || !gv->isConstant() || !gv->hasDefinitiveInitializer())
        return true;

      auto storedval = get_operand(gv->getInitializer());
      if (!storedval) {
        *out << "ERROR: Unsupported constant: ";
        stringstream s;
        s << *gv->getInitializer();
        auto str = std::move(s).str();
        if (str.size() > 250)
          *out << "[too large]\n";
        else
          *out << str << '\n';
        return false;
      }

      stores.emplace(GV->getName(),
                     make_unique<Store>(*GV, *storedval, GV->getAlignment()));
      return true;
    };

    // Ensure all src globals exist in target as well
    for (auto *gv : gvsInSrc) {
      auto name = string_view(gv->getName()).substr(1);
      if (Fn.getGlobalVar(gv->getName())) {
        // ok
      } else if (auto *tgt_gv = getGlobalVariable(name)) {
        if (!get_operand(tgt_gv))
          return {};
      } else if (auto *tgt_fn = f.getParent()->getFunction(name)) {
        // registers the declaration as well: its attributes are needed for
        // indirect calls
        if (!get_operand(tgt_fn))
          return {};
      } else {
        // import from src
        // FIXME: this is wrong for IPO
        auto new_var = make_unique<GlobalVariable>(*gv);
        gen_initializer(new_var.get());
        Fn.addConstant(std::move(new_var));
      }
    }

    // Converting initializer may add new global variables to Fn
    // (Fn.numConstants() increases in that case)
    for (unsigned i = 0; i != Fn.numConstants(); ++i) {
      auto GV = dynamic_cast<GlobalVariable *>(&Fn.getConstant(i));
      if (GV && !gen_initializer(GV))
        return {};
    }

    for (auto &itm : stores)
      // Insert stores in lexicographical order of global var's names
      BB->addInstr(std::move(itm.second));

    if (BB->empty())
      Fn.removeBB(*BB);
    else
      BB->addInstr(make_unique<Branch>(Fn.getBB(entry_name)));

    return Fn;
  }
};
}

namespace llvm_util {

initializer::initializer(ostream &os, const llvm::DataLayout &DL) {
  init_llvm_utils(os, DL);
}

optional<IR::Function>
llvm2alive(llvm::Function &F, const llvm::TargetLibraryInfo &TLI, bool IsSrc,
           const vector<GlobalVariable*> &gvsInSrc) {
  return llvm2alive_(F, TLI, IsSrc, gvsInSrc).run();
}
}
