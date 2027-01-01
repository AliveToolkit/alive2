; @f may not write to %p

declare void @f(ptr) memory(argmem: write)

define void @src(ptr %p) {
  store i8 1, ptr %p
  call void @f(ptr %p)
  ret void
}

define void @tgt(ptr %p) {
  store i8 2, ptr %p
  call void @f(ptr %p)
  ret void
}

; ERROR: Mismatch in memory
