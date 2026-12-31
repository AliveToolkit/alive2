; ERROR: Target is more poisonous than source

define <2 x i8> @src(<2 x i8> %v) {
  %r = call <2 x i8> @llvm.vector.reverse.v2i8(<2 x i8> %v)
  ret <2 x i8> %r
}

define <2 x i8> @tgt(<2 x i8> %v) {
  %r = call <2 x i8> @llvm.vector.reverse.v2i8(<2 x i8> range(i8 0, 2) %v)
  ret <2 x i8> %r
}
