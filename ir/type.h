#pragma once

// Copyright (c) 2018-present The Alive2 Authors.
// Distributed under the MIT license that can be found in the LICENSE file.

#include "ir/attrs.h"
#include "smt/expr.h"

#include <functional>
#include <memory>
#include <optional>
#include <ostream>
#include <string>
#include <utility>
#include <vector>

namespace smt { class Model; }

namespace IR {

static constexpr unsigned max_vector_elements = 65535;

// vscale is a type variable. Scalable types only have a concrete size after
// fixup(). Use VectorType::getVScale() to get the vscale of the current typing.
smt::expr vscale_var();

class AggregateType;
class FloatType;
class IntType;
class StructType;
class SymbolicType;
class VectorType;
class VoidType;
class State;
struct StateValue;

class Type {
protected:
  std::string name;
  smt::expr var(const char *var, unsigned bits) const;
  smt::expr typeVar() const;
  smt::expr is(unsigned t) const;
  smt::expr isInt() const;
  smt::expr isFloat() const;
  smt::expr isPtr() const;
  smt::expr isArray() const;
  smt::expr isVector() const;
  smt::expr isStruct() const;

public:
  Type(std::string &&name) : name(std::move(name)) {}
  virtual unsigned bits() const = 0;
  virtual unsigned np_bits(bool fromInt) const;

  // to use when one needs the corresponding SMT type
  virtual IR::StateValue getDummyValue(bool non_poison) const = 0;

  virtual smt::expr getTypeConstraints() const = 0;
  virtual smt::expr sizeVar() const;
  virtual smt::expr scalarSize() const;
  smt::expr operator==(const Type &rhs) const;
  virtual void fixup(const smt::Model &m) = 0;

  virtual bool isIntType() const;
  virtual bool isFloatType() const;
  virtual bool isPtrType() const;
  virtual bool isArrayType() const;
  virtual bool isStructType() const;
  virtual bool isVectorType() const;
  bool isAggregateType() const;
  bool isVoid() const;

  virtual smt::expr enforceIntType(unsigned bits = 0) const;
  smt::expr enforceIntOrPtrType() const;
  virtual smt::expr enforcePtrType() const;
  virtual smt::expr enforceStructType() const;
  virtual smt::expr enforceAggregateType(
    std::vector<Type*> *element_types = nullptr) const;
  virtual smt::expr enforceFloatType() const;
  smt::expr enforceScalarType() const;

  smt::expr enforceVectorType() const;
  // enforce same number of elements if other is a vector
  smt::expr enforceVectorTypeIff(const Type &other) const;
  smt::expr enforceVectorTypeEquiv(const Type &other) const;
  smt::expr enforceVectorTypeSameChildTy(const Type &other) const;
  virtual smt::expr enforceVectorType(
    const std::function<smt::expr(const Type&)> &enforceElem) const;
  smt::expr enforceScalarOrVectorType(
    const std::function<smt::expr(const Type&)> &enforceElem) const;

  smt::expr enforceIntOrVectorType(unsigned bits = 0) const;
  smt::expr enforceIntOrFloatOrPtrOrVectorType() const;
  smt::expr enforceIntOrPtrOrVectorType() const;
  smt::expr enforceFloatOrVectorType() const;
  smt::expr enforcePtrOrVectorType() const;

  virtual const IntType* getAsIntType() const;
  virtual const FloatType* getAsFloatType() const;
  virtual const AggregateType* getAsAggregateType() const;
  virtual const StructType* getAsStructType() const;

  virtual smt::expr toBV(smt::expr e) const;
  virtual IR::StateValue toBV(IR::StateValue v) const;
  virtual smt::expr fromBV(smt::expr e) const;
  virtual IR::StateValue fromBV(IR::StateValue v) const;

  virtual smt::expr toInt(State &s, smt::expr v) const;
  virtual IR::StateValue toInt(State &s, IR::StateValue v) const;
  virtual smt::expr fromInt(smt::expr v) const;
  virtual IR::StateValue fromInt(IR::StateValue v) const;

  // combine existing poison value in BV repr with a new boolean expr
  smt::expr combine_poison(const smt::expr &boolean,
                           const smt::expr &orig) const;

  // returns pair of refinement constraints for <poison, !poison && value>
  virtual std::pair<smt::expr, smt::expr>
    refines(State &src_s, State &tgt_s, const StateValue &src,
            const StateValue &tgt) const = 0;

  virtual StateValue mkUndef(State &s) const;
  virtual smt::expr
    mkInput(State &s, const char *name, const ParamAttrs &attrs) const = 0;
  virtual std::pair<smt::expr, smt::expr>
    mkUndefInput(State &s, const ParamAttrs &attrs) const;

  virtual void printVal(std::ostream &os, const State &s,
                        const smt::expr &e) const = 0;

  virtual void print(std::ostream &os) const = 0;
  friend std::ostream& operator<<(std::ostream &os, const Type &t);
  std::string toString() const;

  static VoidType voidTy;

  virtual ~Type();
};


class VoidType final : public Type {
public:
  VoidType() : Type("void") {}
  unsigned bits() const override;
  IR::StateValue getDummyValue(bool non_poison) const override;
  smt::expr getTypeConstraints() const override;
  void fixup(const smt::Model &m) override;
  std::pair<smt::expr, smt::expr>
    refines(State &src_s, State &tgt_s, const StateValue &src,
            const StateValue &tgt) const override;
  smt::expr
    mkInput(State &s, const char *name, const ParamAttrs &attrs) const override;
  void printVal(std::ostream &os, const State &s,
                const smt::expr &e) const override;
  void print(std::ostream &os) const override;
};


class IntType : public Type {
  unsigned bitwidth = 0;
  bool defined = false;

public:
  IntType(std::string &&name) : Type(std::move(name)) {}
  IntType(std::string &&name, unsigned bitwidth)
    : Type(std::move(name)), bitwidth(bitwidth), defined(true) {}

  unsigned bits() const override;
  IR::StateValue getDummyValue(bool non_poison) const override;
  smt::expr getTypeConstraints() const override;
  smt::expr sizeVar() const override;
  smt::expr operator==(const IntType &rhs) const;
  void fixup(const smt::Model &m) override;
  bool isIntType() const override;
  smt::expr enforceIntType(unsigned bits = 0) const override;
  const IntType* getAsIntType() const override;
  std::pair<smt::expr, smt::expr>
    refines(State &src_s, State &tgt_s, const StateValue &src,
            const StateValue &tgt) const override;
  smt::expr
    mkInput(State &s, const char *name, const ParamAttrs &attrs) const override;
  void printVal(std::ostream &os, const State &s,
                const smt::expr &e) const override;
  void print(std::ostream &os) const override;
};


// Padding after an element of a scalable aggregate. The element has
// vscale * data_bits bits, and it's allocated vscale * space_bytes bytes.
// The padding may be empty for some values of vscale.
class ScalablePaddingType final : public IntType {
  uint64_t space_bytes, data_bits;

public:
  ScalablePaddingType(std::string &&name, uint64_t space_bytes,
                      uint64_t data_bits)
    : IntType(std::move(name)), space_bytes(space_bytes),
      data_bits(data_bits) {}

  unsigned np_bits(bool fromInt) const override;
  smt::expr getTypeConstraints() const override;
  smt::expr sizeVar() const override;
  void print(std::ostream &os) const override;
};


class FloatType final : public Type {
public:
  enum FpType {
    Half, Float, Double, Quad, BFloat, Unknown
  };

private:
  FpType fpType = Unknown;
  bool defined = false;

  unsigned expBits() const;
  unsigned fractionBits() const;
  bool isNaNInt(const smt::expr &e) const;

public:
  FloatType(std::string &&name) : Type(std::move(name)) {}
  FloatType(std::string &&name, FpType fpType)
    : Type(std::move(name)), fpType(fpType), defined(true) {}
  unsigned bits() const override;
  FpType getFpType() const { return fpType; };

  smt::expr getDummyFloat() const;
  smt::expr getFloat(const smt::expr &v) const;
  smt::expr fromFloat(State &s, const smt::expr &fp, const Type &from_type,
                      unsigned nary, const smt::expr &a,
                      const smt::expr &b = {}, const smt::expr &c = {},
                      bool quiets_nans = false) const;
  smt::expr isNaN(const smt::expr &v, bool signalling) const;

  IR::StateValue getDummyValue(bool non_poison) const override;
  smt::expr getTypeConstraints() const override;
  smt::expr sizeVar() const override;
  smt::expr operator==(const FloatType &rhs) const;
  void fixup(const smt::Model &m) override;
  bool isFloatType() const override;
  smt::expr enforceFloatType() const override;
  const FloatType* getAsFloatType() const override;
  std::pair<smt::expr, smt::expr>
    refines(State &src_s, State &tgt_s, const StateValue &src,
            const StateValue &tgt) const override;
  smt::expr
    mkInput(State &s, const char *name, const ParamAttrs &attrs) const override;
  void printVal(std::ostream &os, const State &s,
                const smt::expr &e) const override;
  void print(std::ostream &os) const override;
};


class PtrType final : public Type {
  unsigned addr_space = 0;
  bool defined = false;
  smt::expr ASVar() const;
public:
  // symbolic addr space ptr
  PtrType(std::string &&name) : Type(std::move(name)) {}

  PtrType(unsigned addr_space);
  unsigned bits() const override;
  unsigned np_bits(bool fromInt) const override;
  IR::StateValue getDummyValue(bool non_poison) const override;
  smt::expr getTypeConstraints() const override;
  smt::expr sizeVar() const override;
  smt::expr operator==(const PtrType &rhs) const;
  void fixup(const smt::Model &m) override;
  bool isPtrType() const override;
  smt::expr enforcePtrType() const override;
  smt::expr toInt(State &s, smt::expr v) const override;
  IR::StateValue toInt(State &s, IR::StateValue v) const override;
  smt::expr fromInt(smt::expr v) const override;
  IR::StateValue fromInt(IR::StateValue v) const override;
  std::pair<smt::expr, smt::expr>
    refines(State &src_s, State &tgt_s, const StateValue &src,
            const StateValue &tgt) const override;
  StateValue mkUndef(State &s) const override;
  smt::expr
    mkInput(State &s, const char *name, const ParamAttrs &attrs) const override;
  std::pair<smt::expr, smt::expr>
    mkUndefInput(State &s, const ParamAttrs &attrs) const override;
  void printVal(std::ostream &os, const State &s,
                const smt::expr &e) const override;
  void print(std::ostream &os) const override;
};


// don't create these directly; use vectors, arrays, or structs
class AggregateType : public Type {
protected:
  std::vector<Type*> children;
  std::vector<bool> is_padding;
  std::vector<std::unique_ptr<SymbolicType>> sym;
  unsigned elements;
  // non-zero for scalable vectors, which have vscale * this elements
  unsigned vscale_min_elements = 0;
  bool defined = false;

  AggregateType(std::string &&name, bool symbolic = true);
  AggregateType(std::string &&name, std::vector<Type*> &&children,
                std::vector<bool> &&is_padding);

public:
  smt::expr numElements() const;
  smt::expr numElementsExcludingPadding() const;
  unsigned numElementsConst() const { return elements; }
  unsigned numPaddingsConst() const;

  StateValue aggregateVals(const std::vector<StateValue> &vals) const;
  StateValue extract(const StateValue &val, unsigned index,
                     bool fromInt = false) const;
  Type& getChild(unsigned index) const { return *children[index]; }
  bool isPadding(unsigned i) const { return is_padding[i]; }
  // Maps an index that ignores paddings to the index in children.
  unsigned paddedIndex(unsigned idx) const;

  unsigned bits() const override;
  unsigned np_bits(bool fromInt) const override;
  // Padding is filled with poison regardless of non_poison.
  IR::StateValue getDummyValue(bool non_poison) const override;
  smt::expr getTypeConstraints() const override;
  smt::expr sizeVar() const override;
  smt::expr operator==(const AggregateType &rhs) const;
  void fixup(const smt::Model &m) override;
  smt::expr enforceAggregateType(
    std::vector<Type *> *element_types) const override;
  smt::expr toBV(smt::expr e) const override;
  IR::StateValue toBV(IR::StateValue v) const override;
  smt::expr fromBV(smt::expr e) const override;
  IR::StateValue fromBV(IR::StateValue v) const override;
  smt::expr toInt(State &s, smt::expr v) const override;
  IR::StateValue toInt(State &s, IR::StateValue v) const override;
  smt::expr fromInt(smt::expr v) const override;
  IR::StateValue fromInt(IR::StateValue v) const override;
  std::pair<smt::expr, smt::expr>
    refines(State &src_s, State &tgt_s, const StateValue &src,
            const StateValue &tgt) const override;
  StateValue mkUndef(State &s) const override;
  smt::expr
    mkInput(State &s, const char *name, const ParamAttrs &attrs) const override;
  unsigned numPointerElements() const;
  void printVal(std::ostream &os, const State &s,
                const smt::expr &e) const override;
  const AggregateType* getAsAggregateType() const override;
};


class ArrayType final : public AggregateType {
public:
  ArrayType(std::string &&name) : AggregateType(std::move(name)) {}
  ArrayType(std::string &&name, unsigned elements, Type &elementTy,
            Type *paddingTy = nullptr);

  bool isArrayType() const override;
  void print(std::ostream &os) const override;
};


class VectorType final : public AggregateType {
  bool vscale_fixed = false;

public:
  VectorType(std::string &&name) : AggregateType(std::move(name)) {}
  VectorType(std::string &&name, unsigned elements, Type &elementTy,
             bool scalable = false);

  bool isScalable() const { return vscale_min_elements != 0; }
  // 1 if the vector isn't scalable. Only valid after fixup().
  unsigned getVScale() const {
    return isScalable() ? elements / vscale_min_elements : 1;
  }
  smt::expr sizeVar() const override;
  void fixup(const smt::Model &m) override;
  // Undo fixup(): vscale is unknown again, and the type has its minimum size
  void resetVScale();

  IR::StateValue extract(const IR::StateValue &vector,
                         const smt::expr &index) const;
  IR::StateValue update(const IR::StateValue &vector,
                        const IR::StateValue &val,
                        const smt::expr &idx) const;
  smt::expr getTypeConstraints() const override;
  smt::expr scalarSize() const override;
  bool isVectorType() const override;
  smt::expr enforceVectorType(
    const std::function<smt::expr(const Type&)> &enforceElem) const override;
  void print(std::ostream &os) const override;
};


class StructType final : public AggregateType {
public:
  StructType(std::string &&name) : AggregateType(std::move(name)) {}
  StructType(std::string &&name, std::vector<Type*> &&children,
             std::vector<bool> &&is_padding);

  bool isStructType() const override;
  smt::expr enforceStructType() const override;
  const StructType* getAsStructType() const override;
  void print(std::ostream &os) const override;
};


class SymbolicType final : public Type {
public:
  enum TypeNum { Int, Float, Ptr, Array, Vector, Struct, Undefined };

private:
  TypeNum typ = Undefined;
  std::optional<IntType> i;
  std::optional<FloatType> f;
  std::optional<PtrType> p;
  std::optional<ArrayType> a;
  std::optional<VectorType> v;
  std::optional<StructType> s;

public:
  SymbolicType(std::string &&name);
  // use mask of (1 << TypeNum)
  SymbolicType(std::string &&name, unsigned type_mask);

  unsigned bits() const override;
  unsigned np_bits(bool fromInt) const override;
  IR::StateValue getDummyValue(bool non_poison) const override;
  smt::expr getTypeConstraints() const override;
  smt::expr sizeVar() const override;
  smt::expr scalarSize() const override;
  smt::expr operator==(const Type &rhs) const;
  void fixup(const smt::Model &m) override;
  bool isIntType() const override;
  bool isFloatType() const override;
  bool isPtrType() const override;
  bool isArrayType() const override;
  bool isStructType() const override;
  bool isVectorType() const override;
  smt::expr enforceIntType(unsigned bits = 0) const override;
  smt::expr enforcePtrType() const override;
  smt::expr enforceStructType() const override;
  smt::expr enforceAggregateType(
    std::vector<Type*> *element_types) const override;
  smt::expr enforceFloatType() const override;
  smt::expr enforceVectorType(
    const std::function<smt::expr(const Type&)> &enforceElem) const override;
  const IntType* getAsIntType() const override;
  const FloatType* getAsFloatType() const override;
  const AggregateType* getAsAggregateType() const override;
  const StructType* getAsStructType() const override;
  smt::expr toBV(smt::expr e) const override;
  IR::StateValue toBV(IR::StateValue v) const override;
  smt::expr fromBV(smt::expr e) const override;
  IR::StateValue fromBV(IR::StateValue v) const override;
  smt::expr toInt(State &s, smt::expr v) const override;
  IR::StateValue toInt(State &s, IR::StateValue v) const override;
  smt::expr fromInt(smt::expr v) const override;
  IR::StateValue fromInt(IR::StateValue v) const override;
  std::pair<smt::expr, smt::expr>
    refines(State &src_s, State &tgt_s, const StateValue &src,
            const StateValue &tgt) const override;
  StateValue mkUndef(State &s) const override;
  smt::expr
    mkInput(State &s, const char *name, const ParamAttrs &attrs) const override;
  std::pair<smt::expr, smt::expr>
    mkUndefInput(State &s, const ParamAttrs &attrs) const override;
  void printVal(std::ostream &os, const State &s,
                const smt::expr &e) const override;
  void print(std::ostream &os) const override;
};


bool hasPtr(const Type &t);
bool isNonPtrVector(const Type &t);
unsigned minVectorElemSize(const Type &t);
uint64_t getCommonAccessSize(const Type &ty);
}
