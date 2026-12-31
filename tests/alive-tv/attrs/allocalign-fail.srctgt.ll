; ERROR: Target is more poisonous than source

declare ptr @my_alloc(i32, i32 allocalign)

define ptr @src() {
  %p = call ptr @my_alloc(i32 noundef 320, i32 noundef 64)
  ret ptr %p
}

define ptr @tgt() {
  %p = call align 128 ptr @my_alloc(i32 noundef 320, i32 noundef 64)
  ret ptr %p
}
