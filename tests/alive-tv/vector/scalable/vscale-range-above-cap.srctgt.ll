; If src's vscale_range lies above the vscales checked by default, its
; smallest vscale is checked instead.
; CHECK: 2 correct transformations
; CHECK: 1 incorrect transformations
; CHECK: 0 failed-to-prove transformations
; CHECK: 0 Alive2 errors

define i64 @src_exact() vscale_range(8,8) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}
define i64 @tgt_exact() vscale_range(8,8) {
  ret i64 8
}

; lane 7 exists at vscale 8
define i8 @src_lane(<vscale x 1 x i8> %x) vscale_range(8,16) {
  %e = extractelement <vscale x 1 x i8> %x, i64 7
  ret i8 %e
}
define i8 @tgt_lane(<vscale x 1 x i8> %x) vscale_range(8,16) {
  %r = call <vscale x 1 x i8> @llvm.vector.reverse.nxv1i8(<vscale x 1 x i8> %x)
  %v = call i64 @llvm.vscale.i64()
  %i = sub i64 %v, 8
  %e = extractelement <vscale x 1 x i8> %r, i64 %i
  ret i8 %e
}

define i64 @src_wrong() vscale_range(8,16) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}
define i64 @tgt_wrong() vscale_range(8,16) {
  ret i64 4
}
