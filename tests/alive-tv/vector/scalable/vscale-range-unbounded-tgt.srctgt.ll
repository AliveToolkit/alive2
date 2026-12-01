; A target without vscale_range has no upper bound on vscale, so it isn't UB
; at vscales above 1024.
; CHECK: Checked vscale = 2048
; CHECK: Transformation seems to be correct!

define i64 @src() vscale_range(2048,2048) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}

define i64 @tgt() {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}
