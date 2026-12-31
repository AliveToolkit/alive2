; TEST-ARGS: -vscale=8
; CHECK: Returned #x00000028

define i32 @main() {
  %v = call i32 @llvm.vscale.i32()
  %x = insertelement <vscale x 4 x i32> poison, i32 %v, i32 31
  %e = extractelement <vscale x 4 x i32> %x, i32 31
  %r = add i32 %e, 32
  ret i32 %r
}
