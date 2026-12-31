; nsz: the sign of zero is nondeterministic
define float @src(i8 %x) {
  %r = sitofp nsz i8 %x to float
  ret float %r
}

define float @tgt(i8 %x) {
  %z = icmp eq i8 %x, 0
  %f = sitofp i8 %x to float
  %r = select i1 %z, float -0.0, float %f
  ret float %r
}

; ninf: the largest finite half is 65504
define half @src1(i32 %x) {
  %r = uitofp ninf i32 %x to half
  ret half %r
}

define half @tgt1(i32 %x) {
  %c = icmp ult i32 %x, 65520
  %f = uitofp i32 %x to half
  %r = select i1 %c, half %f, half poison
  ret half %r
}

define <2 x float> @src2(<2 x i8> %x) {
  %m = and <2 x i8> %x, splat (i8 127)
  %r = sitofp nnan ninf nsz afn <2 x i8> %m to <2 x float>
  ret <2 x float> %r
}

define <2 x float> @tgt2(<2 x i8> %x) {
  %m = and <2 x i8> %x, splat (i8 127)
  %r = uitofp ninf nsz nneg <2 x i8> %m to <2 x float>
  ret <2 x float> %r
}

; never NaN nor infinity
define float @src3(i8 %x) {
  %r = uitofp i8 %x to float
  ret float %r
}

define float @tgt3(i8 %x) {
  %r = uitofp nnan ninf i8 %x to float
  ret float %r
}
