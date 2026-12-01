; RVV-style function (zvl128b => vscale_range(2,1024)) whose semantics depend
; on vscale. --max-vscale checks every power of two from the vscale_range
; minimum up to the given one.
; TEST-ARGS: --max-vscale=64 --disable-undef-input
; CHECK: Checked vscale = 2
; CHECK: Checked vscale = 4
; CHECK: Checked vscale = 8
; CHECK: Checked vscale = 16
; CHECK: Checked vscale = 32
; CHECK: Checked vscale = 64

define i32 @src(<vscale x 4 x i32> %x) vscale_range(2,1024) {
  %vs = call i64 @llvm.vscale.i64()
  %vf = mul i64 %vs, 4
  %last = sub i64 %vf, 1
  %e = extractelement <vscale x 4 x i32> %x, i64 %last
  ret i32 %e
}

define i32 @tgt(<vscale x 4 x i32> %x) vscale_range(2,1024) {
  %vs = call i64 @llvm.vscale.i64()
  %vf = shl nuw nsw i64 %vs, 2
  %last = add nsw i64 %vf, -1
  %e = extractelement <vscale x 4 x i32> %x, i64 %last
  ret i32 %e
}
