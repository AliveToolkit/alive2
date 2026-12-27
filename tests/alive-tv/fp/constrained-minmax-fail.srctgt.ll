; ERROR: Value mismatch
; CHECK-NOT: Transformation seems to be correct!
; CHECK: = constrained_fminnum double

; a signaling NaN operand can neither be ignored nor returned unchanged

define double @src_snan_num() strictfp {
  %r = call double @llvm.experimental.constrained.minnum.f64(double 0x7FF0000000000001, double 1.0, metadata !"fpexcept.strict")
  ret double %r
}

define double @tgt_snan_num() strictfp {
  ret double 1.0
}

define double @src_num_snan() strictfp {
  %r = call double @llvm.experimental.constrained.maxnum.f64(double 1.0, double 0x7FF0000000000001, metadata !"fpexcept.ignore")
  ret double %r
}

define double @tgt_num_snan() strictfp {
  ret double 1.0
}

define double @src_snan_unchanged() strictfp {
  %r = call double @llvm.experimental.constrained.minnum.f64(double 0x7FF0000000000001, double 1.0, metadata !"fpexcept.strict")
  ret double %r
}

define double @tgt_snan_unchanged() strictfp {
  ret double 0x7FF0000000000001
}

; a quiet NaN operand is ignored

define double @src_qnan() strictfp {
  %r = call double @llvm.experimental.constrained.minnum.f64(double 0x7FF8000000000000, double 1.0, metadata !"fpexcept.strict")
  ret double %r
}

define double @tgt_qnan() strictfp {
  ret double 0x7FF8000000000000
}

; the sign is only non-deterministic for zeros of opposite sign

define double @src_same_sign() strictfp {
  %r = call double @llvm.experimental.constrained.minnum.f64(double 0.0, double 0.0, metadata !"fpexcept.strict")
  ret double %r
}

define double @tgt_same_sign() strictfp {
  ret double -0.0
}

; minnum without nsz orders signed zeros, the constrained version does not

define double @src_plain() {
  %r = call double @llvm.minnum.f64(double 0.0, double -0.0)
  ret double %r
}

define double @tgt_plain() strictfp {
  %r = call double @llvm.experimental.constrained.minnum.f64(double 0.0, double -0.0, metadata !"fpexcept.strict")
  ret double %r
}

; minimum orders signed zeros, even if constrained

define double @src_minimum() strictfp {
  %r = call double @llvm.experimental.constrained.minimum.f64(double 0.0, double -0.0, metadata !"fpexcept.strict")
  ret double %r
}

define double @tgt_minimum() strictfp {
  ret double 0.0
}
