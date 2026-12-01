; Without an upper bound in vscale_range, --max-vscale may go past 1024.
; TEST-ARGS: --max-vscale=2048
; CHECK: Checked vscale = 1024
; CHECK: Checked vscale = 2048
; CHECK: Transformation seems to be correct!

define i64 @src() vscale_range(1024,0) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}

define i64 @tgt() vscale_range(1024,0) {
  %v = call i64 @llvm.vscale.i64()
  %r = add i64 %v, 0
  ret i64 %r
}
