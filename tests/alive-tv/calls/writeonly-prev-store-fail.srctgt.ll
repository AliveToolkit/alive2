; https://github.com/AliveToolkit/alive2/issues/1489

declare void @f() memory(write)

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
