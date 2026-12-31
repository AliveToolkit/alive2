; It's correct if vscale = 4
; CHECK: : incorrect
; ERROR: Value mismatch

define i64 @src() vscale_range(4,1024) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}

define i64 @tgt() vscale_range(4,1024) {
  ret i64 4
}
