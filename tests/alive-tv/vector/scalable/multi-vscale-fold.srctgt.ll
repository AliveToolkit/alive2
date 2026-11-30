; Folding vscale to a constant is wrong unless vscale_range pins it.
; ERROR: Value mismatch

define i64 @src() vscale_range(1,4) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}

define i64 @tgt() vscale_range(1,4) {
  ret i64 2
}
