; TEST-ARGS: -passes=correlated-propagation

; CVP infers the range of the return value. That's not a change in @f.
define internal i32 @callee(i32 noundef %x) {
  %min = call i32 @llvm.umin.i32(i32 %x, i32 42)
  ret i32 %min
}

define i32 @f() {
  %r = call i32 @callee(i32 noundef -1)
  ret i32 %r
}
