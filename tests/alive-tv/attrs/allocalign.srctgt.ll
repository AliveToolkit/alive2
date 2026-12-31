; allocalign without allocsize

declare ptr @my_alloc(i32, i32 allocalign)
declare ptr @my_alloc2(i32, i32)

define ptr @src() {
  %p = call align 16 ptr @my_alloc(i32 noundef 320, i32 noundef 64)
  ret ptr %p
}

define ptr @tgt() {
  %p = call align 64 ptr @my_alloc(i32 noundef 320, i32 noundef 64)
  ret ptr %p
}

define ptr @src1() {
  %p = call ptr @my_alloc2(i32 noundef 320, i32 allocalign noundef 64)
  ret ptr %p
}

define ptr @tgt1() {
  %p = call align 64 ptr @my_alloc2(i32 noundef 320, i32 allocalign noundef 64)
  ret ptr %p
}
