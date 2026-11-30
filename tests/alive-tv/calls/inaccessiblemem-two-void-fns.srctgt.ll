declare void @v(i32) memory(inaccessiblemem: readwrite) nounwind
declare void @f() memory(inaccessiblemem: readwrite) nounwind

define void @src(i32 %x) {
  call void @v(i32 %x)
  call void @f()
  ret void
}

define void @tgt(i32 %x) {
  call void @v(i32 %x)
  call void @f()
  ret void
}
