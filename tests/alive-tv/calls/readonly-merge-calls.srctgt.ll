; the call in %a of tgt may match either of the src calls, but must not write

declare i64 @f(i64)
define i64 @src(i1 %c, i64 %x, i64 %y, ptr %q) {
  br i1 %c, label %a, label %b
a:
  %r1 = call i64 @f(i64 %x) memory(read)
  ret i64 %r1
b:
  %r2 = call i64 @f(i64 %y)
  ret i64 %r2
}
define i64 @tgt(i1 %c, i64 %x, i64 %y, ptr %q) {
  br i1 %c, label %a, label %b
a:
  %r1 = call i64 @f(i64 %x)
  ret i64 %r1
b:
  %r2 = call i64 @f(i64 %y)
  ret i64 %r2
}
