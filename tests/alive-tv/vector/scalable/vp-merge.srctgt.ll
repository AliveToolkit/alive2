; TEST-ARGS: --single-vscale=2
; lanes past evl come from the third operand

define i32 @src(<vscale x 2 x i1> %m, <vscale x 2 x i32> %a, <vscale x 2 x i32> %b) {
  %r = call <vscale x 2 x i32> @llvm.vp.merge.nxv2i32(<vscale x 2 x i1> %m, <vscale x 2 x i32> %a, <vscale x 2 x i32> %b, i32 3)
  %e = extractelement <vscale x 2 x i32> %r, i64 3
  ret i32 %e
}

define i32 @tgt(<vscale x 2 x i1> %m, <vscale x 2 x i32> %a, <vscale x 2 x i32> %b) {
  %e = extractelement <vscale x 2 x i32> %b, i64 3
  ret i32 %e
}
