; A range attribute on an intrinsic's argument must be honored: %x is 0 or 1.
define i32 @src(i32 %x) {
  %r = call i32 @llvm.umin.i32(i32 range(i32 0, 2) %x, i32 1)
  ret i32 %r
}

define i32 @tgt(i32 %x) {
  %r = and i32 %x, 1
  ret i32 %r
}
