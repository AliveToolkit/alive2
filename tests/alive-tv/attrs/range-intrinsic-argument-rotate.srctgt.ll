; The range of the sign-extended amount does not hold for the zero-extended
; one, so keeping the attribute turns the rotate into poison.
; ERROR: Target is more poisonous than source

define i8 @src(i8 %x, i4 %amt) {
  %ext = sext i4 %amt to i8
  %r = call i8 @llvm.fshl.i8(i8 %x, i8 %x, i8 range(i8 -8, 8) %ext)
  ret i8 %r
}

define i8 @tgt(i8 %x, i4 %amt) {
  %ext = zext i4 %amt to i8
  %r = call i8 @llvm.fshl.i8(i8 %x, i8 %x, i8 range(i8 -8, 8) %ext)
  ret i8 %r
}
