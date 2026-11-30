; TEST-ARGS: --single-vscale=2
; SKIP-IDENTITY
; ERROR: Source's vscale_range excludes --single-vscale=2

define i64 @src() vscale_range(4,4) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}

define i64 @tgt() vscale_range(4,4) {
  ret i64 4
}
