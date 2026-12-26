; ERROR: Value mismatch
; CHECK-NOT: Transformation seems to be correct!
; CHECK: = constrained_fminnum double

; the sign is only non-deterministic for zeros of opposite sign

define double @src_same_sign() {
  %r = call double @llvm.experimental.constrained.minnum.f64(double 0.0, double 0.0, metadata !"fpexcept.strict")
  ret double %r
}

define double @tgt_same_sign() {
  ret double -0.0
}

; minnum without nsz orders signed zeros, the constrained version does not

define double @src_plain() {
  %r = call double @llvm.minnum.f64(double 0.0, double -0.0)
  ret double %r
}

define double @tgt_plain() {
  %r = call double @llvm.experimental.constrained.minnum.f64(double 0.0, double -0.0, metadata !"fpexcept.strict")
  ret double %r
}

; minimum orders signed zeros, even if constrained

define double @src_minimum() {
  %r = call double @llvm.experimental.constrained.minimum.f64(double 0.0, double -0.0, metadata !"fpexcept.strict")
  ret double %r
}

define double @tgt_minimum() {
  ret double 0.0
}
