; TEST-ARGS: -disable-undef-input

; the last lane is lane 4 * vscale - 1
define i1 @src(i32 %base, i32 %n) {
  %m = call <vscale x 4 x i1> @llvm.get.active.lane.mask.nxv4i1.i32(i32 %base, i32 %n)
  %vs = call i64 @llvm.vscale.i64()
  %lanes = shl i64 %vs, 2
  %last = sub i64 %lanes, 1
  %r = extractelement <vscale x 4 x i1> %m, i64 %last
  ret i1 %r
}

define i1 @tgt(i32 %base, i32 %n) {
  %vs = call i64 @llvm.vscale.i64()
  %lanes = shl i64 %vs, 2
  %last = sub i64 %lanes, 1
  %b = zext i32 %base to i64
  %l = zext i32 %n to i64
  %iv = add i64 %b, %last
  %r = icmp ult i64 %iv, %l
  ret i1 %r
}
