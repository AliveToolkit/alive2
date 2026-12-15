; The range is on the scalar offset: an offset of 2 is valid for the splice but
; outside the range.
; ERROR: Target is more poisonous than source

define <2 x i8> @src(<2 x i8> %a, <2 x i8> %b, i32 %k) {
  %r = call <2 x i8> @llvm.vector.splice.left.v2i8(<2 x i8> %a, <2 x i8> %b, i32 %k)
  ret <2 x i8> %r
}

define <2 x i8> @tgt(<2 x i8> %a, <2 x i8> %b, i32 %k) {
  %r = call <2 x i8> @llvm.vector.splice.left.v2i8(<2 x i8> %a, <2 x i8> %b, i32 range(i32 0, 2) %k)
  ret <2 x i8> %r
}
