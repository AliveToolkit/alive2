; ERROR: Source is more defined than target
; tgt's call sees a memory that differs from each of src's calls at a different
; offset.

declare i32 @g() memory(read) willreturn nounwind

define void @src(ptr %p) {
  store i32 1, ptr %p, align 1
  call i32 @g()
  store i32 16777216, ptr %p, align 1
  call i32 @g()
  store i32 0, ptr %p, align 1
  ret void
}

define void @tgt(ptr %p) {
  store i32 0, ptr %p, align 1
  call i32 @g()
  ret void
}
