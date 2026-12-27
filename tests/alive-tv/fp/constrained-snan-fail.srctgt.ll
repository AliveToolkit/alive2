; ERROR: Value mismatch
; CHECK-NOT: Transformation seems to be correct!

; constrained operations never return a signaling NaN

define double @src_fadd() strictfp {
  %r = call double @llvm.experimental.constrained.fadd.f64(double 0x7FF0000000000001, double 1.0, metadata !"round.tonearest", metadata !"fpexcept.ignore")
  ret double %r
}

define double @tgt_fadd() strictfp {
  ret double 0x7FF0000000000001
}

define double @src_sqrt() strictfp {
  %r = call double @llvm.experimental.constrained.sqrt.f64(double 0x7FF0000000000001, metadata !"round.tonearest", metadata !"fpexcept.ignore")
  ret double %r
}

define double @tgt_sqrt() strictfp {
  ret double 0x7FF0000000000001
}

define double @src_fma() strictfp {
  %r = call double @llvm.experimental.constrained.fma.f64(double 1.0, double 1.0, double 0x7FF0000000000001, metadata !"round.tonearest", metadata !"fpexcept.ignore")
  ret double %r
}

define double @tgt_fma() strictfp {
  ret double 0x7FF0000000000001
}

define double @src_minimum() strictfp {
  %r = call double @llvm.experimental.constrained.minimum.f64(double 0x7FF0000000000001, double 1.0, metadata !"fpexcept.ignore")
  ret double %r
}

define double @tgt_minimum() strictfp {
  ret double 0x7FF0000000000001
}

define double @src_fpext() strictfp {
  %r = call double @llvm.experimental.constrained.fpext.f64.f32(float 0x7FF4000000000000, metadata !"fpexcept.ignore")
  ret double %r
}

define double @tgt_fpext() strictfp {
  ret double 0x7FF4000000000000
}

define float @src_fptrunc() strictfp {
  %r = call float @llvm.experimental.constrained.fptrunc.f32.f64(double 0x7FF4000000000000, metadata !"round.tonearest", metadata !"fpexcept.ignore")
  ret float %r
}

define float @tgt_fptrunc() strictfp {
  ret float 0x7FF4000000000000
}
