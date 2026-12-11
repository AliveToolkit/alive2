declare void @w()
declare void @ia() memory(inaccessiblemem: readwrite)

define i8 @src(ptr %a) {
  %q = load ptr, ptr %a
  store i8 1, ptr %q
  call void @w()
  call void @ia()
  ret i8 1
}

define i8 @tgt(ptr %a) {
  %q = load ptr, ptr %a
  store i8 1, ptr %q
  %v = load i8, ptr %q
  call void @w()
  call void @ia()
  ret i8 %v
}
