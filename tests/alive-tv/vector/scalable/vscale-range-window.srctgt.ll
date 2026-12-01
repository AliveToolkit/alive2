; The vscales checked start at the minimum of src's vscale_range, so folding
; vscale to that minimum is caught, and the output says which vscales were
; checked.
; CHECK: Checked vscale = 4
; CHECK: Checked vscale = 8 (failed)
; ERROR: Value mismatch

define i64 @src() vscale_range(4,1024) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}

define i64 @tgt() vscale_range(4,1024) {
  ret i64 4
}
