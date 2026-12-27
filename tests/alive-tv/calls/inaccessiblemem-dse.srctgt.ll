; it's fine to remove a dead store across a call that only accesses
; inaccessible memory

@g = global i32 0

declare void @f() memory(inaccessiblemem: readwrite) willreturn nounwind
declare void @h() memory(inaccessiblemem: readwrite) willreturn nounwind

define void @src() {
  call void @f()
  store i32 1, ptr @g
  call void @h()
  store i32 2, ptr @g
  ret void
}

define void @tgt() {
  call void @f()
  call void @h()
  store i32 2, ptr @g
  ret void
}
