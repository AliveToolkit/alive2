define void @fn(ptr %p) {
  %v = load {i8, i16}, ptr %p
  ret void
}

; CHECK: load {i8, padding: i8, i16}
