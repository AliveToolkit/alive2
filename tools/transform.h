#pragma once

// Copyright (c) 2018-present The Alive2 Authors.
// Distributed under the MIT license that can be found in the LICENSE file.

#include "ir/function.h"
#include "ir/state.h"
#include "smt/solver.h"
#include "util/errors.h"
#include <memory>
#include <ostream>
#include <string>
#include <unordered_map>
#include <vector>

class Cache;

namespace tools {

struct TransformPrintOpts {
  bool print_fn_header = true;
  bool skip_tgt = false;
};


struct Transform {
  std::string name;
  IR::Function src, tgt;
  IR::Predicate *precondition = nullptr;

  // If tgt's vscale_range doesn't include src's, add an entry assumption
  // to tgt that makes it UB outside its range. i64 must be a 64-bit IntType.
  void assumeTgtVScaleRange(IR::Type &i64);
  void preprocess();
  void print(std::ostream &os, const TransformPrintOpts &opt = {}) const;
  friend std::ostream& operator<<(std::ostream &os, const Transform &t);
};


class TypingAssignments {
  smt::Solver s, sneg;
  smt::Result r;
  bool has_only_one_solution = false;
  bool is_unsat = false;

public:
  TypingAssignments(const smt::expr &e);
  bool operator!() const { return !(bool)*this; }
  operator bool() const;
  void operator++(void);
  // Return the current typing and advance. Requires a valid current typing;
  // returns a Result without a model if the typing needs no fixup.
  smt::Result takeAndAdvance();
  bool hasSingleTyping() const { return has_only_one_solution; }
  bool hasError() const {
    return !has_only_one_solution && !r.isSat() && !r.isUnsat();
  }

  friend class TransformVerify;
};


class TransformVerify {
  Transform &t;
  std::unordered_map<std::string, const IR::Instr*> tgt_instrs;
  bool check_each_var;
  // Whether src or tgt uses vscale, including entry assumptions inserted
  // by Transform::assumeTgtVScaleRange() when tgt narrows vscale_range.
  bool uses_vscale;

  smt::expr typeConstraints() const;
  std::vector<smt::Result> allTypings(TypingAssignments &ty) const;
  bool allVScalesExcluded() const;
  std::vector<unsigned> vscaleCandidates() const;
  void printVScalesNotChecked(
    std::ostream &os,
    const std::vector<smt::Result> &typings) const;
  void printVScaleChecked(std::ostream &os, bool failed) const;
  void fixupTypes(const smt::Result &typing);

public:
  struct VerifyResult {
    // COMPLETE includes both successful and failed verification; see errs.
    enum Status { COMPLETE, TYPE_ERROR, VSCALE_ERROR };
    Status status = COMPLETE;
    std::string error;
    util::Errors errs;
  };

  TransformVerify(Transform &t, bool check_each_var);
  std::pair<std::unique_ptr<IR::State>,std::unique_ptr<IR::State>> exec() const;
  util::Errors verify() const;
  VerifyResult verifyAll(std::ostream *progress = nullptr);
  TypingAssignments getTypings() const;
  void fixupTypes(const TypingAssignments &ty);
};


void print_model_val(std::ostream &os, IR::State &st, const smt::Model &m,
                     const IR::Value *var, const IR::Type &type,
                     const IR::StateValue &val, unsigned child = 0);

}
