; a poison lane that isn't extracted doesn't matter
define <2 x i32> @src(<2 x i32> %a) {
  %v = shufflevector <2 x i32> %a, <2 x i32> poison, <4 x i32> <i32 2, i32 3, i32 0, i32 1>
  %r = call <2 x i32> @llvm.vector.extract.v2i32.v4i32(<4 x i32> %v, i64 2)
  ret <2 x i32> %r
}

define <2 x i32> @tgt(<2 x i32> %a) {
  ret <2 x i32> %a
}
