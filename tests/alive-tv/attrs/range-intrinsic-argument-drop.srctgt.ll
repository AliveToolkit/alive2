; Dropping a range attribute from an intrinsic's argument is a refinement.
define i32 @src(i32 %x, i32 %y) {
  %r = call i32 @llvm.umin.i32(i32 range(i32 0, 2) %x, i32 %y)
  ret i32 %r
}

define i32 @tgt(i32 %x, i32 %y) {
  %r = call i32 @llvm.umin.i32(i32 %x, i32 %y)
  ret i32 %r
}
