; The range applies to each element of a vector argument.
; ERROR: Target is more poisonous than source

define <2 x i8> @src(<2 x i8> %x, <2 x i8> %y) {
  %r = call <2 x i8> @llvm.umin.v2i8(<2 x i8> %x, <2 x i8> %y)
  ret <2 x i8> %r
}

define <2 x i8> @tgt(<2 x i8> %x, <2 x i8> %y) {
  %r = call <2 x i8> @llvm.umin.v2i8(<2 x i8> range(i8 0, 2) %x, <2 x i8> %y)
  ret <2 x i8> %r
}
