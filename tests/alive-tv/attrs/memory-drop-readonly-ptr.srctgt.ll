declare i64 @f(ptr)

define i64 @src(ptr %p, ptr %q) {
  %r = call i64 @f(ptr %p) memory(read)
  %v = load i64, ptr %q
  %s = add i64 %r, %v
  ret i64 %s
}

define i64 @tgt(ptr %p, ptr %q) {
  %r = call i64 @f(ptr %p)
  %v = load i64, ptr %q
  %s = add i64 %r, %v
  ret i64 %s
}
