; TEST-ARGS: --single-vscale=4
; the index is multiplied by vscale since the result is scalable: lane 1 of
; the result is lane 2 * 4 + 1 of %v
define i32 @src(<vscale x 4 x i32> %v) {
  %s = call <vscale x 2 x i32> @llvm.vector.extract.nxv2i32.nxv4i32(<vscale x 4 x i32> %v, i64 2)
  %e = extractelement <vscale x 2 x i32> %s, i64 1
  ret i32 %e
}

define i32 @tgt(<vscale x 4 x i32> %v) {
  %e = extractelement <vscale x 4 x i32> %v, i64 9
  ret i32 %e
}
