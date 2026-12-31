; Narrowing is rejected even when the selected vscale is in both ranges.
; TEST-ARGS: --single-vscale=2
; ERROR: Function attributes not refined

define i64 @src() vscale_range(1,4) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}

define i64 @tgt() vscale_range(2,4) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}
