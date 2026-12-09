; Single-lane reductions apply nnan/ninf and preserve finite values, including
; the sign of zero with nsz.

define float @src_fmin(<1 x float> noundef %x) {
  %v = extractelement <1 x float> %x, i32 0
  %r = select nnan ninf i1 true, float %v, float poison
  ret float %r
}

define float @tgt_fmin(<1 x float> noundef %x) {
  %r = call nnan ninf nsz float @llvm.vector.reduce.fmin.v1f32(<1 x float> %x)
  ret float %r
}

define float @src_fmax(<1 x float> noundef %x) {
  %v = extractelement <1 x float> %x, i32 0
  %r = select nnan ninf i1 true, float %v, float poison
  ret float %r
}

define float @tgt_fmax(<1 x float> noundef %x) {
  %r = call nnan ninf nsz float @llvm.vector.reduce.fmax.v1f32(<1 x float> %x)
  ret float %r
}

define float @src_fminimum(<1 x float> noundef %x) {
  %v = extractelement <1 x float> %x, i32 0
  %r = select nnan ninf i1 true, float %v, float poison
  ret float %r
}

define float @tgt_fminimum(<1 x float> noundef %x) {
  %r = call nnan ninf nsz float @llvm.vector.reduce.fminimum.v1f32(<1 x float> %x)
  ret float %r
}

define float @src_fmaximum(<1 x float> noundef %x) {
  %v = extractelement <1 x float> %x, i32 0
  %r = select nnan ninf i1 true, float %v, float poison
  ret float %r
}

define float @tgt_fmaximum(<1 x float> noundef %x) {
  %r = call nnan ninf nsz float @llvm.vector.reduce.fmaximum.v1f32(<1 x float> %x)
  ret float %r
}
