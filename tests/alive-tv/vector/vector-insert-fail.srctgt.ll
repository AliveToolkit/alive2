; ERROR: Value mismatch
; the lanes that aren't overwritten come from the first operand
define <4 x i32> @src(<4 x i32> noundef %v, <2 x i32> noundef %s) {
  %r = call <4 x i32> @llvm.vector.insert.v4i32.v2i32(<4 x i32> %v, <2 x i32> %s, i64 2)
  ret <4 x i32> %r
}

define <4 x i32> @tgt(<4 x i32> noundef %v, <2 x i32> noundef %s) {
  %r = shufflevector <2 x i32> %s, <2 x i32> poison, <4 x i32> <i32 0, i32 1, i32 0, i32 1>
  ret <4 x i32> %r
}
