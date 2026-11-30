; vscale_range is a precondition, so the target may not narrow it when the
; function depends on vscale.
; ERROR: Source is more defined than target

define i64 @src() vscale_range(1,4) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}

define i64 @tgt() vscale_range(2,4) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}
