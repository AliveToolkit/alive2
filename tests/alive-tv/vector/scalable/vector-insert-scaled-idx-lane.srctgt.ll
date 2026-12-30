; TEST-ARGS: --single-vscale=4
; lane 1 of the subvector goes to lane 2 * 4 + 1 of the result
define i32 @src(<vscale x 4 x i32> %v, <vscale x 2 x i32> %s) {
  %r = call <vscale x 4 x i32> @llvm.vector.insert.nxv4i32.nxv2i32(<vscale x 4 x i32> %v, <vscale x 2 x i32> %s, i64 2)
  %e = extractelement <vscale x 4 x i32> %r, i64 9
  ret i32 %e
}

define i32 @tgt(<vscale x 4 x i32> %v, <vscale x 2 x i32> %s) {
  %e = extractelement <vscale x 2 x i32> %s, i64 1
  ret i32 %e
}
