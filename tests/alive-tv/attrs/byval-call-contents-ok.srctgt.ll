declare i32 @g(ptr byval(i64))

define i32 @src() {
  %p = alloca i64
  %q = alloca i64
  store i32 1, ptr %p
  store i32 1, ptr %q
  %r = call i32 @g(ptr byval(i64) %p)
  ret i32 %r
}

define i32 @tgt() {
  %p = alloca i64
  %q = alloca i64
  store i32 1, ptr %p
  store i64 1, ptr %q
  %r = call i32 @g(ptr byval(i64) %q)
  ret i32 %r
}
