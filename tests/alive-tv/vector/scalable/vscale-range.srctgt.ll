; TEST-ARGS: --single-vscale=4
define i64 @src() vscale_range(4,4) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}

define i64 @tgt() vscale_range(4,4) {
  ret i64 4
}
