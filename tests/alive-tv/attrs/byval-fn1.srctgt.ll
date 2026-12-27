define i1 @src(ptr %0, ptr byval(i32) %1) {
  %q = call ptr @f(ptr %0)
  %b = getelementptr inbounds i8, ptr %1, i64 1
  %r = getelementptr inbounds i8, ptr %q, i64 1
  %c = icmp eq ptr %r, %b
  ret i1 %c
}

define i1 @tgt(ptr %0, ptr byval(i32) %1) {
  %q = call ptr @f(ptr %0)
  ret i1 false
}

declare ptr @f(ptr)

; @get can't return %p if it has not escaped

define i8 @src1(ptr byval(i8) %p) {
  call void @f_nocapture(ptr captures(none) %p)
  %q = call ptr @get()
  store i8 1, ptr %p
  store i8 2, ptr %q
  %v = load i8, ptr %p
  ret i8 %v
}

define i8 @tgt1(ptr byval(i8) %p) {
  call void @f_nocapture(ptr captures(none) %p)
  %q = call ptr @get()
  store i8 1, ptr %p
  store i8 2, ptr %q
  ret i8 1
}

define i8 @src2(ptr byval(i8) %p, ptr %x) {
  call void @f_capture(ptr %x)
  %q = call ptr @get()
  store i8 1, ptr %p
  store i8 2, ptr %q
  %v = load i8, ptr %p
  ret i8 %v
}

define i8 @tgt2(ptr byval(i8) %p, ptr %x) {
  call void @f_capture(ptr %x)
  %q = call ptr @get()
  store i8 1, ptr %p
  store i8 2, ptr %q
  ret i8 1
}

define i8 @src3(ptr byval(i8) %p) {
  call void @f_byval(ptr byval(i8) %p)
  %q = call ptr @get()
  store i8 1, ptr %p
  store i8 2, ptr %q
  %v = load i8, ptr %p
  ret i8 %v
}

define i8 @tgt3(ptr byval(i8) %p) {
  call void @f_byval(ptr byval(i8) %p)
  %q = call ptr @get()
  store i8 1, ptr %p
  store i8 2, ptr %q
  ret i8 1
}

declare ptr @get()
declare void @f_nocapture(ptr captures(none))
declare void @f_capture(ptr)
declare void @f_byval(ptr byval(i8))
