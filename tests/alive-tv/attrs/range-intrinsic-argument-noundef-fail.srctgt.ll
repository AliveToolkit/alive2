; Without noundef, a value outside the range only makes the result poison.
; ERROR: Source is more defined than target

define i32 @src(i32 %x) {
  %r = call i32 @llvm.umin.i32(i32 range(i32 0, 2) %x, i32 1)
  ret i32 0
}

define i32 @tgt(i32 %x) {
  %c = icmp ult i32 %x, 2
  call void @llvm.assume(i1 %c)
  ret i32 0
}
