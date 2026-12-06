; The type checker used to compute bitwidths mod 2^11, so i2048 had size 0
; and the constant 1 didn't fit in it.

define i2048 @src(i2048 %x) {
  %r = add i2048 %x, 1
  ret i2048 %r
}

define i2048 @tgt(i2048 %x) {
  %r = sub i2048 %x, -1
  ret i2048 %r
}
