; TEST-ARGS: --single-vscale=2
; ERROR: Target is more poisonous than source
; same as vector-insert-oob-poison, but here the insertion is in bounds
define <vscale x 2 x i32> @src(<vscale x 2 x i32> %v, <2 x i32> %s) {
  %r = call <vscale x 2 x i32> @llvm.vector.insert.nxv2i32.v2i32(<vscale x 2 x i32> %v, <2 x i32> %s, i64 2)
  ret <vscale x 2 x i32> %r
}

define <vscale x 2 x i32> @tgt(<vscale x 2 x i32> %v, <2 x i32> %s) {
  ret <vscale x 2 x i32> poison
}
