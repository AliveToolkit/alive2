declare void @f(ptr)

define void @fn(ptr %p) {
  call void @f(ptr %p) memory(read, argmem: readwrite)
  ret void
}

; CHECK: memory(argmem: readwrite, globals: read, inaccessiblemem: read, errno: read, other: read)
