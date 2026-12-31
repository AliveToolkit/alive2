; TEST-ARGS: --max-vscale=64 --disable-undef-input
; CHECK: vscale = 2: correct
; CHECK: vscale = 4: correct
; CHECK: vscale = 8: correct
; CHECK: vscale = 16: correct
; CHECK: vscale = 32: correct
; CHECK: vscale = 64: correct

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
