define void @src() {
  %p = alloca i32
  store i32 0, ptr %p
  call void @writeonly(ptr %p)
  ret void
}

define void @tgt() {
  %p = alloca i32
  call void @writeonly(ptr %p)
  ret void
}

declare void @writeonly(ptr) writeonly
