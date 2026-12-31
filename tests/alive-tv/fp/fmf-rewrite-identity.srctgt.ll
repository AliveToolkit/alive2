define float @src(i1 %c, float %x, float %y) {
  %r = select fast i1 %c, float %x, float %y
  ret float %r
}
define float @tgt(i1 %c, float %x, float %y) {
  %r = select nnan ninf nsz i1 %c, float %x, float %y
  ret float %r
}

define float @src1(i1 %c, float %x, float %y) {
entry:
  br i1 %c, label %then, label %else
then:
  br label %else
else:
  %r = phi reassoc contract arcp afn float [ %x, %entry ], [ %y, %then ]
  ret float %r
}
define float @tgt1(i1 %c, float %x, float %y) {
  %r = select i1 %c, float %y, float %x
  ret float %r
}

define float @src2(<1 x float> %x) {
  %r = call reassoc nnan float @llvm.vector.reduce.fmax.v1f32(<1 x float> %x)
  ret float %r
}
define float @tgt2(<1 x float> %x) {
  %r = extractelement <1 x float> %x, i32 0
  ret float %r
}
