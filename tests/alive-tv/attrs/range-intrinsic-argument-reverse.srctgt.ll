; Each element of %v is 0 or 1, and so is each element of the reversed vector.
define <2 x i8> @src(<2 x i8> %v) {
  %r = call <2 x i8> @llvm.vector.reverse.v2i8(<2 x i8> range(i8 0, 2) %v)
  %m = and <2 x i8> %r, splat (i8 1)
  ret <2 x i8> %m
}

define <2 x i8> @tgt(<2 x i8> %v) {
  %r = call <2 x i8> @llvm.vector.reverse.v2i8(<2 x i8> %v)
  ret <2 x i8> %r
}
