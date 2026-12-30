; TEST-ARGS: --single-vscale=2
; %v has 4 lanes, and the index isn't scaled since the result is fixed-length
define <2 x i32> @src(<vscale x 2 x i32> %v) {
  %r = call <2 x i32> @llvm.vector.extract.v2i32.nxv2i32(<vscale x 2 x i32> %v, i64 2)
  ret <2 x i32> %r
}

define <2 x i32> @tgt(<vscale x 2 x i32> %v) {
  %e0 = extractelement <vscale x 2 x i32> %v, i64 2
  %e1 = extractelement <vscale x 2 x i32> %v, i64 3
  %r0 = insertelement <2 x i32> poison, i32 %e0, i64 0
  %r1 = insertelement <2 x i32> %r0, i32 %e1, i64 1
  ret <2 x i32> %r1
}
