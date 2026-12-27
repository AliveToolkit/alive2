define i2048 @src(i2048 %x) {
  %r = add i2048 %x, 1
  ret i2048 %r
}

define i2048 @tgt(i2048 %x) {
  %r = sub i2048 %x, -1
  ret i2048 %r
}
