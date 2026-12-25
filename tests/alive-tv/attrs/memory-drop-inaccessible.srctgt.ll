declare i64 @f(i64)

define i64 @src(i64 %x) {
  %r = call i64 @f(i64 %x) memory(read)
  ret i64 %r
}

define i64 @tgt(i64 %x) {
  %r = call i64 @f(i64 %x) memory(read, inaccessiblemem: readwrite)
  ret i64 %r
}
