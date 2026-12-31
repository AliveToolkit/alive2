declare void @f(ptr) memory(read, argmem: readwrite) willreturn nounwind

define void @src(ptr %p, ptr %q) {
  store i8 1, ptr %p
  call void @f(ptr %q)
  ret void
}

define void @tgt(ptr %p, ptr %q) {
  ret void
}

; ERROR: Mismatch in memory
