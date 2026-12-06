; The type checker used to compute bitwidths mod 2^11, so the i2048 result
; had size 0 and was rejected by the integer type constraints.

define i2048 @src(i8 %x) {
  %r = call i2048 @llvm.ucmp.i2048.i8(i8 %x, i8 %x)
  ret i2048 %r
}

define i2048 @tgt(i8 %x) {
  ret i2048 0
}
