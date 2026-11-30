; The target may widen vscale_range.
; CHECK: Transformation seems to be correct!

define i64 @src() vscale_range(2,4) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}

define i64 @tgt() {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}
