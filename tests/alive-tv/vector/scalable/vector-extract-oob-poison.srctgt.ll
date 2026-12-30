; TEST-ARGS: --single-vscale=2
; %v has 4 lanes, so the last 2 of the 4 extracted lanes are out of bounds,
; and this makes the whole result poison
define <4 x i32> @src(<vscale x 2 x i32> %v) {
  ret <4 x i32> poison
}

define <4 x i32> @tgt(<vscale x 2 x i32> %v) {
  %r = call <4 x i32> @llvm.vector.extract.v4i32.nxv2i32(<vscale x 2 x i32> %v, i64 4)
  ret <4 x i32> %r
}
