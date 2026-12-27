; ERROR: Value mismatch

; unlike llvm.vector.reduce.fmin, an sNaN element cannot make the result NaN

define double @src() {
  %r = call double @llvm.vector.reduce.fminimumnum.v3f64(<3 x double> <double 0x7FF4000000000000, double 0.0, double 1.0>)
  ret double %r
}

define double @tgt() {
  ret double 0x7FF8000000000000
}
