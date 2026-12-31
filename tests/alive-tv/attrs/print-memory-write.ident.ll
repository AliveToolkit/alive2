declare void @f(ptr)

define void @fn(ptr %p) {
  call void @f(ptr %p) memory(write, argmem: readwrite)
  ret void
}

; CHECK: memory(argmem: readwrite, globals: write, inaccessiblemem: write, errno: write, other: write)
