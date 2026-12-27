define i2048 @src(i8 %x) {
  %r = call i2048 @llvm.ucmp.i2048.i8(i8 %x, i8 %x)
  ret i2048 %r
}

define i2048 @tgt(i8 %x) {
  ret i2048 0
}
