; TEST-ARGS: -tgt-is-asm
; Infer the alignment of tgt's load from src, regardless of the vscales checked
; for the previous functions.
; CHECK: = load <vscale x 4 x i32>, ptr %p, align 16

define <vscale x 4 x i32> @src(<vscale x 4 x i32> %x) {
  %r = add <vscale x 4 x i32> %x, zeroinitializer
  ret <vscale x 4 x i32> %r
}
define <vscale x 4 x i32> @tgt(<vscale x 4 x i32> %x) {
  ret <vscale x 4 x i32> %x
}

define <vscale x 2 x i64> @src1(ptr %p) {
  %x = load <vscale x 2 x i64>, ptr %p, align 16
  ret <vscale x 2 x i64> %x
}
define <vscale x 2 x i64> @tgt1(ptr %p) {
  %x = load <vscale x 4 x i32>, ptr %p, align 1
  %r = bitcast <vscale x 4 x i32> %x to <vscale x 2 x i64>
  ret <vscale x 2 x i64> %r
}
