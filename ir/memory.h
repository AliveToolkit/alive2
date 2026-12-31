#pragma once

// Copyright (c) 2018-present The Alive2 Authors.
// Distributed under the MIT license that can be found in the LICENSE file.

#include "ir/attrs.h"
#include "ir/functions.h"
#include "ir/pointer.h"
#include "ir/state_value.h"
#include "ir/type.h"
#include "smt/expr.h"
#include "smt/exprs.h"
#include "util/spaceship.h"
#include <compare>
#include <map>
#include <optional>
#include <ostream>
#include <set>
#include <utility>
#include <vector>

namespace smt { class Model; }

namespace IR {

class Memory;
class SMTMemoryAccess;
class State;
struct TypedByte;


// A data structure that represents one byte of memory: bits_byte bits of
// data, where bits_byte is a multiple of 8 and may be more than 8. Its SMT
// encoding (Byte::bitsByte() bits) holds either a pointer byte or a
// non-pointer byte.
// Pointer byte's representation:
//   +-+-------------+-----------+---------------+------------------------+
//   |1| non-poison? |  Pointer  | byte offset   |         padding        |
//   | | (1 bit)     |           | (0-3 bits)    |                        |
//   +-+-------------+-----------+---------------+------------------------+
// Non-pointer byte's representation:
//   +-+------------------------+-------------+---------------------------+
//   |0| non-poison bit(s)      | data        |          padding          |
//   | | (bits_poison_per_byte) | (bits_byte) |                           |
//   +-+------------------------+-------------+---------------------------+
// The leading bit is only present if the program does both pointer
// and non-pointer accesses. The unused bits are unrelated to the padding
// bits of a non-byte-sized value, which live in the data field.


class Byte {
  const Memory &m;
  smt::expr p;

public:
  // Creates a byte with its raw representation.
  Byte(const Memory &m, smt::expr &&byterepr);

  // Creates a pointer byte that represents i'th byte of p.
  // non_poison should be an one-bit vector or boolean.
  Byte(const Memory &m, const StateValue &ptr, unsigned i);

  // Creates a non-pointer byte.
  Byte(const Memory &m, const StateValue &v);

  static Byte mkPoisonByte(const Memory &m);

  smt::expr isPtr() const;
  smt::expr ptrNonpoison() const;
  Pointer ptr() const;
  smt::expr ptrValue() const;
  smt::expr ptrByteoffset() const;
  smt::expr nonptrNonpoison() const;
  smt::expr boolNonptrNonpoison() const;
  smt::expr nonptrValue() const;

  smt::expr isPoison() const;
  smt::expr nonPoison() const;
  smt::expr isZero() const; // zero or null

  bool isAsmMode() const;

  smt::expr castPtrToInt() const;
  smt::expr forceCastToInt() const;

  smt::expr&& operator()() && { return std::move(p); }

  smt::expr operator==(const Byte &rhs) const {
    return p == rhs.p;
  }

  bool eq(const Byte &rhs) const {
    return p.eq(rhs.p);
  }

  static unsigned bitsByte();

  friend std::ostream& operator<<(std::ostream &os, const Byte &byte);
};


enum DataType {
  DATA_NONE = 0,
  DATA_INT = 1,
  DATA_PTR = 2,
  DATA_ANY = DATA_INT | DATA_PTR
};

struct TypedByte {
  Byte byte;
  DataType type;

  bool isAsmMode() const { return byte.isAsmMode(); }
  smt::expr isPtr() const;
  smt::expr forceCastToInt() const;
  smt::expr nonPoison() const;
  smt::expr isPoison() const;
  smt::expr nonptrNonpoison() const { return byte.nonptrNonpoison(); }
  smt::expr boolNonptrNonpoison() const { return byte.boolNonptrNonpoison(); }
  smt::expr ptrNonpoison() const { return byte.ptrNonpoison(); }
  Pointer ptr() const { return byte.ptr(); }
  smt::expr nonptrValue() const { return byte.nonptrValue(); }
  smt::expr castPtrToInt() const { return byte.castPtrToInt(); }
  smt::expr ptrValue() const { return byte.ptrValue(); }
  smt::expr ptrByteoffset() const { return byte.ptrByteoffset(); }
  smt::expr refined(const TypedByte &other) const;
};


class Memory {
  State *state;

  class AliasSet {
    std::vector<bool> local, non_local;

  public:
    AliasSet(const Memory &m); // no alias
    AliasSet(const Memory &m1, const Memory &m2); // no alias
    size_t size(bool local) const;

    int isFullUpToAlias(bool local) const; // >= 0 if up to
    bool mayAlias(bool local, unsigned bid) const;
    unsigned numMayAlias(bool local) const;

    smt::expr mayAlias(bool local, const smt::expr &bid) const;

    void setMayAlias(bool local, unsigned bid);
    void setMayAliasUpTo(bool local, unsigned limit); // [0, limit]
    void setNoAlias(bool local, unsigned bid);

    void intersectWith(const AliasSet &other);
    void unionWith(const AliasSet &other);

    void computeAccessStats() const;
    static void printStats(std::ostream &os);

    auto operator<=>(const AliasSet &rhs) const = default;

    void print(std::ostream &os) const;
  };

  struct MemBlock {
    smt::expr val; // array: short offset -> Byte
    std::set<smt::expr> undef;
    unsigned char type = DATA_ANY;

    MemBlock() = default;
    MemBlock(smt::expr &&val) : val(std::move(val)) {}
    MemBlock(smt::expr &&val, DataType type)
      : val(std::move(val)), type(type) {}

    std::weak_ordering operator<=>(const MemBlock &rhs) const;
  };

  std::vector<MemBlock> non_local_block_val;
  std::vector<MemBlock> local_block_val;

  smt::expr non_local_block_liveness; // BV w/ 1 bit per bid (1 if live)
  smt::expr local_block_liveness;

  // TODO: change from short idx to arg number
  smt::expr has_stored_arg; // (short idx, short offset) -> bool

  // record which pointers have been stored to non-local ptrs
  // bid -> offset*, is_set_incomplete
  // when used with a lambda, is_set_incomplete becomes true
  std::vector<std::pair<std::set<smt::expr>, bool>> stored_pointers;

  void record_stored_pointer(uint64_t bid, const smt::expr &offset);

  smt::FunctionExpr local_blk_addr; // bid -> (bits_size_t - 1)
  smt::FunctionExpr local_blk_size;
  smt::FunctionExpr local_blk_align;
  smt::FunctionExpr local_blk_kind;
  smt::FunctionExpr local_blk_family;

  smt::FunctionExpr non_local_blk_size;
  smt::FunctionExpr non_local_blk_align;
  smt::FunctionExpr non_local_blk_kind;

  std::vector<std::pair<unsigned, bool>> byval_blks; /// <bid, is_const>
  std::vector<smt::expr> escaped_byval; // whether each of byval_blks escaped
  AliasSet escaped_local_blks;
  AliasSet observed_addrs;

  void escape_helper(const smt::expr &ptr, bool escapes);
  void escapeByval(const smt::expr &ptr, const smt::expr &is_ptr);

  bool hasEscapedLocals() const {
    return escaped_local_blks.numMayAlias(true) > 0;
  }

  std::map<smt::expr, AliasSet> ptr_alias; // blockid -> alias
  unsigned next_nonlocal_bid = 0;
  unsigned nextNonlocalBid();
  unsigned numCurrentNonLocals() const;

  static bool observesAddresses();
  static int isInitialMemBlock(const smt::expr &e, bool match_any_init);
  static bool isInitialMemoryOrLoad(const smt::expr &e, bool match_any_init);

  unsigned numLocals() const;
  unsigned numNonlocals() const;

  smt::expr isBlockAlive(const smt::expr &bid, bool local) const;

  void mkNonlocalValAxioms(const smt::expr &block) const;
  void mkInitialMemAxioms(const smt::expr &block) const;

  bool mayalias(const Pointer &p, bool local, unsigned bid,
                const smt::expr &offset, const smt::expr &bytes, uint64_t align,
                bool write) const;

  AliasSet computeAliasing(const Pointer &ptr, const smt::expr &bytes,
                           uint64_t align, bool write) const;

  void access(const Pointer &ptr, const smt::expr &bytes, uint64_t align,
              bool write,
              const std::function<void(MemBlock&, const Pointer&, unsigned,
                                       bool, smt::expr&&)> &fn);

  std::vector<TypedByte> load(const Pointer &ptr, unsigned bytes,
                              std::set<smt::expr> &undef, uint64_t align,
                              bool left2right = true);
  StateValue load(const Pointer &ptr, const Type &type,
                  std::set<smt::expr> &undef, uint64_t align);

  DataType data_type(const std::vector<std::pair<unsigned, smt::expr>> &data,
                     bool full_store) const;

  void store(const Pointer &ptr,
             const std::vector<std::pair<unsigned, smt::expr>> &data,
             const std::set<smt::expr> &undef, uint64_t align,
             DataType orig_type = DATA_ANY);
  void store(const StateValue &val, const Type &type, unsigned offset,
             std::vector<std::pair<unsigned, smt::expr>> &data);

  void storeLambda(const Pointer &ptr, const smt::expr &offset,
                   const smt::expr &bytes,
                   const std::vector<std::pair<unsigned, smt::expr>> &data,
                   const std::set<smt::expr> &undef, uint64_t align,
                   bool full_write = false, DataType orig_type = DATA_ANY);

  // to implement the 'initializes' parameter attribute
  smt::expr hasStored(const Pointer &p, const smt::expr &bytes) const;
  void record_store(const Pointer &p, const smt::expr &bytes);

  smt::expr blockRefined(const Pointer &src, const Pointer &tgt) const;
  smt::expr blockValRefined(const Pointer &src, const Memory &tgt,
                            unsigned bid, std::set<smt::expr> &undef,
                            bool full_check) const;

  void mkLocalDisjAddrAxioms(const smt::expr &allocated,
                             const smt::expr &short_bid,
                             const smt::expr &size, const smt::expr &align,
                             unsigned align_bits);

  Memory(const Memory&) = default;

public:
  enum BlockKind {
    MALLOC, CXX_NEW, STACK, GLOBAL, CONSTGLOBAL
  };

  // TODO: missing local_* equivalents
  class CallState {
    // These vectors may be shorter than the number of blocks (or empty).
    // Missing blocks aren't modified by the call.
    std::vector<smt::expr> non_local_block_val;
    std::vector<smt::expr> non_local_sizes;
    smt::expr non_local_liveness;
    smt::expr writes_block;
    smt::expr writes_args;
    smt::expr reads_args;
    smt::expr frees_block;

    smt::expr getSize(unsigned bid) const;

  public:
    smt::expr writes(unsigned idx) const;
    smt::expr writesArg(unsigned idx) const;
    smt::expr readsArg(unsigned idx) const;
    smt::expr accessesArgs() const;
    static CallState mkIf(const smt::expr &cond, const CallState &then,
                          const CallState &els);
    smt::expr operator==(const CallState &rhs) const;
    auto operator<=>(const CallState &rhs) const = default;
    friend class Memory;
  };

  Memory(State &state);
  Memory(Memory&&) = default;
  Memory& operator=(Memory&&) = default;

  Memory dup() const { return *this; }
  Memory dupNoRead() const;

  void mkAxioms(const Memory &other) const;

  static void resetGlobals();
  void syncWithSrc(const Memory &src);

  void markByVal(unsigned bid, bool is_const);
  smt::expr mkInput(const char *name, const ParamAttrs &attrs);
  std::pair<smt::expr, smt::expr> mkUndefInput(const ParamAttrs &attrs);

  struct FnRetData {
    smt::expr size;
    smt::expr align;
    smt::expr family;
    smt::expr var;

    static FnRetData mkIf(const smt::expr &cond, const FnRetData &a,
                          const FnRetData &b);
    auto operator<=>(const FnRetData &rhs) const = default;
  };

  std::pair<smt::expr,FnRetData>
  mkFnRet(const char *name, const std::vector<PtrInput> &ptr_inputs,
          bool is_local, const FnRetData *data = nullptr);
  CallState mkCallState(const std::string &fnname, bool nofree,
                        unsigned num_ptr_args, const SMTMemoryAccess &access);
  void setState(const CallState &st, const SMTMemoryAccess &access,
                const std::vector<PtrInput> &ptr_inputs);

  // Allocates a new memory block and returns (pointer expr, allocated).
  // If bid is not specified, it creates a fresh block id by increasing
  // last_bid.
  // If bid is specified, the bid is used, and last_bid is not increased.
  // In this case, it is caller's responsibility to give a unique bid.
  // The newly assigned bid is stored to bid_out if bid_out != nullptr.
  // Returns <pointer if allocated, allocated?>
  std::pair<smt::expr, smt::expr> alloc(const smt::expr *size, uint64_t align,
      BlockKind blockKind, const smt::expr &precond = true,
      const smt::expr &nonnull = false,
      std::optional<unsigned> bid = std::nullopt, unsigned *bid_out = nullptr,
      bool is_function = false, unsigned family = 0);

  // Start lifetime of a local block.
  void startLifetime(const StateValue &ptr);

  // Constrain freeze pointer to currently used blocks for POR optimization
  void constrainFreezePointer(const Pointer &ptr);

  // If unconstrained is true, the pointer offset, liveness, and block kind
  // are not checked.
  void free(const StateValue &ptr, bool unconstrained);

  static unsigned getStoreByteSize(const Type &ty);
  static unsigned getInaccessibleBid();
  void store(const smt::expr &ptr, const StateValue &val, const Type &type,
             uint64_t align, const std::set<smt::expr> &undef_vars);
  std::pair<StateValue, std::pair<smt::AndExpr, smt::expr>>
    load(const smt::expr &ptr, const Type &type, uint64_t align);

  // raw load; NB: no UB check
  TypedByte raw_load(const Pointer &p, std::set<smt::expr> &undef_vars);
  TypedByte raw_load(const Pointer &p);

  void memset(const smt::expr &ptr, const StateValue &val,
              const smt::expr &bytesize, uint64_t align,
              const std::set<smt::expr> &undef_vars, bool deref_check = true,
              bool full_write = false);

  void memset_pattern(const smt::expr &ptr, const smt::expr &pattern,
                      const smt::expr &bytesize, unsigned pattern_length);

  void memcpy(const smt::expr &dst, const smt::expr &src,
              const smt::expr &bytesize, uint64_t align_dst, uint64_t align_src,
              bool move);

  // full copy of memory blocks
  void copy(const Pointer &src, const Pointer &dst);

  smt::expr ptr2int(const smt::expr &ptr, bool escape = true);
  smt::expr int2ptr(const smt::expr &val);

  // Check if the given number of bytes at src in this memory are refined by
  // those at tgt in other. The pointers may refer to different blocks.
  smt::expr bytesRefined(const Pointer &src, Memory &other, const Pointer &tgt,
                         const smt::expr &bytes, std::set<smt::expr> &undef);

  std::tuple<smt::expr, Pointer, std::set<smt::expr>>
    refined(const Memory &other, bool fncall,
            const std::vector<PtrInput> *set_ptrs = nullptr,
            const std::vector<PtrInput> *set_ptrs_other = nullptr,
            bool cmp_inaccessible = true) const;

  void escapeLocalPtr(const smt::expr &ptr, const smt::expr &is_ptr);
  void observesAddr(const Pointer &ptr, bool escapes);

  smt::expr returnChecks() const;
  smt::expr checkNocapture() const;
  smt::expr checkInitializes() const;

  static Memory mkIf(const smt::expr &cond, Memory &&then, Memory &&els);

  auto operator<=>(const Memory &rhs) const = default;

  static void printAliasStats(std::ostream &os) {
    AliasSet::printStats(os);
  }

  bool isAsmMode() const;
  State& getState() const { return *state; }

  void print(std::ostream &os, const smt::Model &m) const;
  friend std::ostream& operator<<(std::ostream &os, const Memory &m);

  friend class Pointer;

private:
  static unsigned bitsAlignmentInfo();
  smt::expr mk_block_val_array(unsigned bid) const;
  TypedByte raw_load(bool local, unsigned bid, const smt::expr &offset) const;
  void print_array(std::ostream &os, const smt::expr &a,
                   unsigned indent = 0) const;
};

}
