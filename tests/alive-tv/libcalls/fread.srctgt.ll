declare i64 @fread(ptr, i64, i64, ptr)

define i64 @src(ptr %buf, i64 %size, i64 %n, ptr %f) {
  %r = call i64 @fread(ptr %buf, i64 %size, i64 %n, ptr %f)
  ret i64 %r
}

define i64 @tgt(ptr %buf, i64 %size, i64 %n, ptr %f) {
  %r = call i64 @fread(ptr writeonly %buf, i64 %size, i64 %n, ptr %f)
  ret i64 %r
}
