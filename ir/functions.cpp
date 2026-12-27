// Copyright (c) 2018-present The Alive2 Authors.
// Distributed under the MIT license that can be found in the LICENSE file.

#include "ir/functions.h"

using namespace smt;

namespace IR {

expr PtrInput::implies(const PtrInput &rhs) const {
  // TODO: for byval, compare the contents rather than the pointers
  return implies_attrs(rhs) && val == rhs.val && idx == rhs.idx;
}

expr PtrInput::implies_attrs(const PtrInput &rhs) const {
  // The alignment of byval arguments is part of the ABI, so it can't change
  return byval == rhs.byval &&
         byval_align == rhs.byval_align &&
         rhs.noread   .implies(noread) &&
         rhs.nowrite  .implies(nowrite) &&
         rhs.nocapture.implies(nocapture);
}

}
