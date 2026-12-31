; The source is always UB if vscale = 1
; CHECK: WARNING: Source function is always UB
; CHECK: Transformation seems to be correct!

define i64 @src() {
  %v = call i64 @llvm.vscale.i64()
  %d = lshr i64 %v, 1
  %q = udiv i64 8, %d
  ret i64 %q
}

define i64 @tgt() {
  %v = call i64 @llvm.vscale.i64()
  %d = lshr i64 %v, 1
  %q = udiv exact i64 8, %d
  ret i64 %q
}
