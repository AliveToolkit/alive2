; ERROR: Target is more poisonous than source

define <4 x i8> @src(<2 x i8> %a, <2 x i8> %b) {
  %r = call <4 x i8> @llvm.vector.interleave2.v4i8(<2 x i8> %a, <2 x i8> %b)
  ret <4 x i8> %r
}

define <4 x i8> @tgt(<2 x i8> %a, <2 x i8> %b) {
  %r = call <4 x i8> @llvm.vector.interleave2.v4i8(<2 x i8> %a, <2 x i8> range(i8 0, 2) %b)
  ret <4 x i8> %r
}
