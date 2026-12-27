; constrained minnum/maxnum follow IEEE 754-2008: either zero may be returned,
; regardless of nsz

define double @src_min_pos() strictfp {
  %r = call double @llvm.experimental.constrained.minnum.f64(double 0.0, double -0.0, metadata !"fpexcept.strict")
  ret double %r
}

define double @tgt_min_pos() strictfp {
  ret double 0.0
}

define double @src_min_neg() strictfp {
  %r = call double @llvm.experimental.constrained.minnum.f64(double 0.0, double -0.0, metadata !"fpexcept.strict")
  ret double %r
}

define double @tgt_min_neg() strictfp {
  ret double -0.0
}

define double @src_max_pos() strictfp {
  %r = call double @llvm.experimental.constrained.maxnum.f64(double -0.0, double 0.0, metadata !"fpexcept.ignore")
  ret double %r
}

define double @tgt_max_pos() strictfp {
  ret double 0.0
}

define double @src_max_neg() strictfp {
  %r = call double @llvm.experimental.constrained.maxnum.f64(double -0.0, double 0.0, metadata !"fpexcept.ignore")
  ret double %r
}

define double @tgt_max_neg() strictfp {
  ret double -0.0
}

define double @src_nsz(double noundef %x, double noundef %y) strictfp {
  %r = call nsz double @llvm.experimental.constrained.minnum.f64(double %x, double %y, metadata !"fpexcept.strict")
  ret double %r
}

define double @tgt_nsz(double noundef %x, double noundef %y) strictfp {
  %r = call double @llvm.experimental.constrained.minnum.f64(double %x, double %y, metadata !"fpexcept.strict")
  ret double %r
}

define double @src_no_nsz(double noundef %x, double noundef %y) strictfp {
  %r = call double @llvm.experimental.constrained.minnum.f64(double %x, double %y, metadata !"fpexcept.strict")
  ret double %r
}

define double @tgt_no_nsz(double noundef %x, double noundef %y) strictfp {
  %r = call nsz double @llvm.experimental.constrained.minnum.f64(double %x, double %y, metadata !"fpexcept.strict")
  ret double %r
}

; a signaling NaN operand yields a quiet NaN

define double @src_snan() strictfp {
  %r = call double @llvm.experimental.constrained.minnum.f64(double 0x7FF0000000000001, double 1.0, metadata !"fpexcept.strict")
  ret double %r
}

define double @tgt_snan() strictfp {
  ret double 0x7FF8000000000000
}

define double @src_snan_payload() strictfp {
  %r = call double @llvm.experimental.constrained.maxnum.f64(double 1.0, double 0x7FF0000000000001, metadata !"fpexcept.strict")
  ret double %r
}

define double @tgt_snan_payload() strictfp {
  ret double 0x7FF8000000000001
}

; a quiet NaN operand is ignored

define double @src_qnan() strictfp {
  %r = call double @llvm.experimental.constrained.minnum.f64(double 0x7FF8000000000000, double 1.0, metadata !"fpexcept.strict")
  ret double %r
}

define double @tgt_qnan() strictfp {
  ret double 1.0
}
