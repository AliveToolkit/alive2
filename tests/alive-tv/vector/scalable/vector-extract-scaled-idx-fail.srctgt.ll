; TEST-ARGS: --single-vscale=4
; ERROR: Value mismatch
; wrong, since the index isn't multiplied by vscale
define i32 @src(<vscale x 4 x i32> noundef %v) {
  %s = call <vscale x 2 x i32> @llvm.vector.extract.nxv2i32.nxv4i32(<vscale x 4 x i32> %v, i64 2)
  %e = extractelement <vscale x 2 x i32> %s, i64 1
  ret i32 %e
}

define i32 @tgt(<vscale x 4 x i32> noundef %v) {
  %e = extractelement <vscale x 4 x i32> %v, i64 3
  ret i32 %e
}
