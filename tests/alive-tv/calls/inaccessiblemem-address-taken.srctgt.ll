declare void @f()

define void @src(ptr %p) {
  store ptr @f, ptr %p
  call void @f()
  ret void
}

define void @tgt(ptr %p) {
  store ptr @f, ptr %p
  %q = load ptr, ptr %p
  call void %q()
  ret void
}
