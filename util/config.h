#pragma once

// Copyright (c) 2018-present The Alive2 Authors.
// Distributed under the MIT license that can be found in the LICENSE file.

#include <string>
#include <ostream>

namespace util::config {

extern bool symexec_print_each_value;

extern bool skip_smt;

// don't dump if empty
extern std::string smt_benchmark_dir;

extern bool disable_poison_input;

extern bool disable_undef_input;

extern bool tgt_is_asm;

extern bool fail_if_src_is_ub;

/// This is a special mode to verify that LLVM's optimizations are not
/// exploiting UB. In particular, we disallow any UB related with arithmetic,
/// but UB related with memory optimizations is OK. UB can only be refined to
/// call @llvm.trap().
extern bool disallow_ub_exploitation;

extern bool debug;

extern bool quiet;

extern unsigned src_unroll_cnt;

extern unsigned tgt_unroll_cnt;

// The maximum number of bits to use for offset computations. Note that this may
// impact correctness, if values involved in offset computations exceed the
// maximum.
extern unsigned max_offset_bits;

// Max bits for size_t. This limits the internal address space, like max block
// size and size of pointers (not to be confused with program pointer size).
extern unsigned max_sizet_bits;

// Number of vscales (consecutive powers of two) to check scalable vectors at.
// If 1, vscale is fixed to vscale_value and scalable vectors have a fixed
// number of elements. Otherwise, vscale is a type variable, and the vscales
// checked start at the minimum of the source's vscale_range (see
// TransformVerify::vscaleCandidates).
extern unsigned num_vscales;

// If nonzero (a power of two), check every power-of-two vscale from the
// minimum of the source's vscale_range up to this, instead of num_vscales.
extern unsigned max_vscale;

// The fixed vscale, or the vscale of the typing currently being verified.
extern unsigned vscale_value;

inline bool fixed_vscale() { return num_vscales == 1; }

std::ostream &dbg();
void set_debug(std::ostream &os);

}
