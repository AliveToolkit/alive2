; @f can read memory, but not %p, and may not write to it

declare void @f() memory(write, inaccessiblemem: readwrite)

define void @src(ptr %p) {
  store i8 1, ptr %p
  call void @f()
  ret void
}

define void @tgt(ptr %p) {
  store i8 2, ptr %p
  call void @f()
  ret void
}

; ERROR: Mismatch in memory
