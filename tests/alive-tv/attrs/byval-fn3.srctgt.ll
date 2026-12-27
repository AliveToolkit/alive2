; ERROR: Value mismatch
; @get may return %p since it has escaped

define i8 @src(ptr byval(i8) %p) {
  call void @f_capture(ptr %p)
  %q = call ptr @get()
  store i8 1, ptr %p
  store i8 2, ptr %q
  %v = load i8, ptr %p
  ret i8 %v
}

define i8 @tgt(ptr byval(i8) %p) {
  call void @f_capture(ptr %p)
  %q = call ptr @get()
  store i8 1, ptr %p
  store i8 2, ptr %q
  ret i8 1
}

declare ptr @get()
declare void @f_capture(ptr)
