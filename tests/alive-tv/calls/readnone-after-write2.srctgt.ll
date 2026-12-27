declare i64 @f(i64)

define i64 @src(i64 %x) {
  %a = call i64 @f(i64 %x)
  %b = call i64 @f(i64 %x) memory(none)
  ret i64 %b
}

define i64 @tgt(i64 %x) {
  %a = call i64 @f(i64 %x)
  ret i64 %a
}
