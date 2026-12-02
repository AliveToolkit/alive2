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
  // by preprocessing when tgt narrows vscale_range.
  bool uses_vscale;

  // Type constraints of src, tgt, and the precondition, without restricting
  // vscale to the candidates
  smt::expr typeConstraints() const;
  // All of ty's typings, in increasing order of vscale; consumes ty. If there
  // is only one typing and it needs no fixup, it is a Result without a model.
  // Check ty.hasError() afterwards.
  std::vector<smt::Result> allTypings(TypingAssignments &ty) const;
  // After getTypings() found no typing: whether that's only because none of
  // the candidate vscales is feasible (e.g., a vector would be too large),
  // rather than a type error.
  bool allVScalesExcluded() const;
  // The vscales getTypings() allows, in increasing order; empty if neither
  // function depends on vscale.
  std::vector<unsigned> vscaleCandidates() const;
  // Why no vscale the options allow is in src's vscale_range.
  std::string vscaleRangeError() const;
  void fixupTypes(const smt::Result &typing);

public:
  struct VerifyResult {
    // COMPLETE includes both successful and failed verification; see errs.
    enum Status { COMPLETE, TYPE_ERROR, VSCALE_ERROR, NO_VSCALES };
    Status status = COMPLETE;
    std::string error;
    util::Errors errs;
  };

  TransformVerify(Transform &t, bool check_each_var);
  std::pair<std::unique_ptr<IR::State>,std::unique_ptr<IR::State>> exec() const;
  util::Errors verify() const;
  // Validate and check all candidate vscales, stopping at the first failure
  // and retaining warnings. Progress is optional; validation errors (including
  // the unchecked vscales for NO_VSCALES) are reported by the caller.
  VerifyResult verifyAll(std::ostream *progress = nullptr);
  TypingAssignments getTypings() const;
  void fixupTypes(const TypingAssignments &ty);
  // Print a line per candidate vscale the typechecker ruled out (e.g., because
  // a vector would be too large). Nothing if vscale is fixed or doesn't matter.
  void printVScalesNotChecked(
    std::ostream &os,
    const std::vector<smt::Result> &typings) const;
  // Print a line saying the current typing's vscale was checked, and whether
  // it failed. Nothing if neither function depends on vscale.
  void printVScaleChecked(std::ostream &os, bool failed) const;
};


void print_model_val(std::ostream &os, IR::State &st, const smt::Model &m,
                     const IR::Value *var, const IR::Type &type,
                     const IR::StateValue &val, unsigned child = 0);

}
