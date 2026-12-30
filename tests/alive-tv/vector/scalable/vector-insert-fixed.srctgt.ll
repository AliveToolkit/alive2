; TEST-ARGS: --single-vscale=2
; %v has 4 lanes, and the index isn't scaled since the subvector is
; fixed-length
define <vscale x 2 x i32> @src(<vscale x 2 x i32> %v, <2 x i32> %s) {
  %r = call <vscale x 2 x i32> @llvm.vector.insert.nxv2i32.v2i32(<vscale x 2 x i32> %v, <2 x i32> %s, i64 2)
  ret <vscale x 2 x i32> %r
}

define <vscale x 2 x i32> @tgt(<vscale x 2 x i32> %v, <2 x i32> %s) {
  %s0 = extractelement <2 x i32> %s, i64 0
  %s1 = extractelement <2 x i32> %s, i64 1
  %v0 = insertelement <vscale x 2 x i32> %v, i32 %s0, i64 2
  %v1 = insertelement <vscale x 2 x i32> %v0, i32 %s1, i64 3
  ret <vscale x 2 x i32> %v1
}
