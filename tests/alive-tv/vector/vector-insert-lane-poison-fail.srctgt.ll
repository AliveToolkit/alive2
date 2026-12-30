; ERROR: Target is more poisonous than source
; a poison subvector only makes the inserted lanes poison
define <4 x i32> @src(<4 x i32> %v) {
  %r = call <4 x i32> @llvm.vector.insert.v4i32.v2i32(<4 x i32> %v, <2 x i32> poison, i64 2)
  ret <4 x i32> %r
}

define <4 x i32> @tgt(<4 x i32> %v) {
  ret <4 x i32> poison
}
