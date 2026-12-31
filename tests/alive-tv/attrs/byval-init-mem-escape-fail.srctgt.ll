; ERROR: Value mismatch

@g = external global ptr
declare void @f(ptr) willreturn

define i8 @src(ptr byval(i8) %p) {
  call void @f(ptr %p)
  %q = load ptr, ptr @g
  store i8 1, ptr %p
  store i8 2, ptr %q
  %v = load i8, ptr %p
  ret i8 %v
}

define i8 @tgt(ptr byval(i8) %p) {
  call void @f(ptr %p)
  %q = load ptr, ptr @g
  store i8 1, ptr %p
  store i8 2, ptr %q
  ret i8 1
}
