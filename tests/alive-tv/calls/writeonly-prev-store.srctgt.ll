; the dead store can be removed, as @f can't read %p

declare void @f() memory(write)

define void @src(ptr %p) {
  store i8 1, ptr %p
  call void @f()
  store i8 2, ptr %p
  ret void
}

define void @tgt(ptr %p) {
  call void @f()
  store i8 2, ptr %p
  ret void
}
