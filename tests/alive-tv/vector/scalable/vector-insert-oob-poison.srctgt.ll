; TEST-ARGS: --single-vscale=1

; %v has 2 lanes, so the insertion is out of bounds, and this makes the whole
; result poison, including the lanes that wouldn't have been overwritten

define <vscale x 2 x i32> @src(<vscale x 2 x i32> %v, <2 x i32> %s) {
  %r = call <vscale x 2 x i32> @llvm.vector.insert.nxv2i32.v2i32(<vscale x 2 x i32> %v, <2 x i32> %s, i64 2)
  ret <vscale x 2 x i32> %r
}

define <vscale x 2 x i32> @tgt(<vscale x 2 x i32> %v, <2 x i32> %s) {
  ret <vscale x 2 x i32> poison
}
