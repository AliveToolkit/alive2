#pragma once

// Copyright (c) 2018-present The Alive2 Authors.
// Distributed under the MIT license that can be found in the LICENSE file.

#include "ir/value.h"
#include <string>
#include <string_view>
#include <utility>
#include <variant>
#include <vector>

namespace IR {

class Constant : public Value {
public:
  Constant(Type &type, std::string &&name) : Value(type, std::move(name)) {}
  void print(std::ostream &os) const override;
};


class IntConst final : public Constant {
  std::variant<int64_t, std::string> val;

public:
  IntConst(Type &type, int64_t val);
  IntConst(Type &type, std::string &&val);
  StateValue toSMT(State &s) const override;
  smt::expr getTypeConstraints() const override;
  auto getInt() const { return std::get_if<int64_t>(&val); }
};


class VScaleConst final : public Constant {
  VectorType &scalable_ty; // any scalable type, to get vscale from
public:
  VScaleConst(Type &type, VectorType &scalable_ty)
    : Constant(type, "vscale"), scalable_ty(scalable_ty) {}
  StateValue toSMT(State &s) const override;
  smt::expr getTypeConstraints() const override;
  void fixupTypes(const smt::Model &m) override;
};


class FloatConst final : public Constant {
  std::string val;
  bool bit_value;
public:
  FloatConst(Type &type, std::string val, bool bit_value);

  StateValue toSMT(State &s) const override;
  smt::expr getTypeConstraints() const override;
};


class ConstantInput final : public Constant {
public:
  ConstantInput(Type &type, std::string &&name)
    : Constant(type, std::move(name)) {}
  StateValue toSMT(State &s) const override;
  smt::expr getTypeConstraints() const override;
};


class ConstantBinOp final : public Constant {
public:
  enum Op { ADD, SUB, SDIV, UDIV };

private:
  Constant &lhs, &rhs;
  Op op;

public:
  ConstantBinOp(Type &type, Constant &lhs, Constant &rhs, Op op);
  StateValue toSMT(State &s) const override;
  smt::expr getTypeConstraints() const override;
};


class ConstantFn final : public Constant {
  enum Fn { LOG2, WIDTH } fn;
  std::vector<Value*> args;

public:
  ConstantFn(Type &type, std::string_view name, std::vector<Value*> &&args);
  StateValue toSMT(State &s) const override;
  smt::expr getTypeConstraints() const override;
};

struct ConstantFnException {
  std::string str;
  ConstantFnException(std::string &&str) : str(std::move(str)) {}
};

std::optional<int64_t> getInt(const IR::Value &val);
uint64_t getIntOr(const IR::Value &val, uint64_t default_value);
}
