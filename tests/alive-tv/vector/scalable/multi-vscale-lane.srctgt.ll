; Lane 1 of a <vscale x 1 x i8> exists only when vscale > 1.
; ERROR: Target is more poisonous than source
; CHECK: <vscale:1 x 1 x i8> %x = <

define i8 @src(<vscale x 1 x i8> %x) {
  %e = extractelement <vscale x 1 x i8> %x, i64 0
  ret i8 %e
}

define i8 @tgt(<vscale x 1 x i8> %x) {
  %e = extractelement <vscale x 1 x i8> %x, i64 1
  ret i8 %e
}
