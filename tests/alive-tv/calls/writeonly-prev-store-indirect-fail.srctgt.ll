; the callee may not write to @g

@g = global i8 0

define void @src(ptr %p) {
  store i8 1, ptr @g
  call void %p() memory(write)
  ret void
}

define void @tgt(ptr %p) {
  store i8 2, ptr @g
  call void %p() memory(write)
  ret void
}

; ERROR: Mismatch in memory
