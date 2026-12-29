; ERROR: Target is more poisonous than source
; CHECK: 8 incorrect transformations
; CHECK-NOT: Transformation seems to be correct!

; Adding nnan or ninf to a single-lane reduction is not valid for arbitrary inputs.

define float @src_fmin_nnan(<1 x float> noundef %x) {
  %r = call float @llvm.vector.reduce.fmin.v1f32(<1 x float> %x)
  ret float %r
}

define float @tgt_fmin_nnan(<1 x float> noundef %x) {
  %r = call nnan float @llvm.vector.reduce.fmin.v1f32(<1 x float> %x)
  ret float %r
}

define float @src_fmin_ninf(<1 x float> noundef %x) {
  %r = call float @llvm.vector.reduce.fmin.v1f32(<1 x float> %x)
  ret float %r
}

define float @tgt_fmin_ninf(<1 x float> noundef %x) {
  %r = call ninf float @llvm.vector.reduce.fmin.v1f32(<1 x float> %x)
  ret float %r
}

define float @src_fmax_nnan(<1 x float> noundef %x) {
  %r = call float @llvm.vector.reduce.fmax.v1f32(<1 x float> %x)
  ret float %r
}

define float @tgt_fmax_nnan(<1 x float> noundef %x) {
  %r = call nnan float @llvm.vector.reduce.fmax.v1f32(<1 x float> %x)
  ret float %r
}

define float @src_fmax_ninf(<1 x float> noundef %x) {
  %r = call float @llvm.vector.reduce.fmax.v1f32(<1 x float> %x)
  ret float %r
}

define float @tgt_fmax_ninf(<1 x float> noundef %x) {
  %r = call ninf float @llvm.vector.reduce.fmax.v1f32(<1 x float> %x)
  ret float %r
}

define float @src_fminimum_nnan(<1 x float> noundef %x) {
  %r = call float @llvm.vector.reduce.fminimum.v1f32(<1 x float> %x)
  ret float %r
}

define float @tgt_fminimum_nnan(<1 x float> noundef %x) {
  %r = call nnan float @llvm.vector.reduce.fminimum.v1f32(<1 x float> %x)
  ret float %r
}

define float @src_fminimum_ninf(<1 x float> noundef %x) {
  %r = call float @llvm.vector.reduce.fminimum.v1f32(<1 x float> %x)
  ret float %r
}

define float @tgt_fminimum_ninf(<1 x float> noundef %x) {
  %r = call ninf float @llvm.vector.reduce.fminimum.v1f32(<1 x float> %x)
  ret float %r
}

define float @src_fmaximum_nnan(<1 x float> noundef %x) {
  %r = call float @llvm.vector.reduce.fmaximum.v1f32(<1 x float> %x)
  ret float %r
}

define float @tgt_fmaximum_nnan(<1 x float> noundef %x) {
  %r = call nnan float @llvm.vector.reduce.fmaximum.v1f32(<1 x float> %x)
  ret float %r
}

define float @src_fmaximum_ninf(<1 x float> noundef %x) {
  %r = call float @llvm.vector.reduce.fmaximum.v1f32(<1 x float> %x)
  ret float %r
}

define float @tgt_fmaximum_ninf(<1 x float> noundef %x) {
  %r = call ninf float @llvm.vector.reduce.fmaximum.v1f32(<1 x float> %x)
  ret float %r
}
