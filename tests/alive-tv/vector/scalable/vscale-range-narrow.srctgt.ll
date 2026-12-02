; we made a policy decision to not allow tgt to narrow down the vscale
; values supported by src, since that breaks the invariant "tgt will
; work where src works"

; ERROR: Source is more defined than target

define i64 @src() vscale_range(1,4) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}

define i64 @tgt() vscale_range(2,4) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}
