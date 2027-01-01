define void @fn(ptr %p) {
  call void (i32, ...) %p(i32 1)
  ret void
}

; CHECK: call void %p(i32 1...)
