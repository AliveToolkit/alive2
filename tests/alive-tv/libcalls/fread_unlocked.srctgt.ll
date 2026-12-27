target triple = "x86_64-unknown-linux-gnu"

declare i64 @fread_unlocked(ptr, i64, i64, ptr)

define i64 @src(ptr %buf, i64 %size, i64 %n, ptr %f) {
  %r = call i64 @fread_unlocked(ptr %buf, i64 %size, i64 %n, ptr %f)
  ret i64 %r
}

define i64 @tgt(ptr %buf, i64 %size, i64 %n, ptr %f) {
  %r = call i64 @fread_unlocked(ptr writeonly %buf, i64 %size, i64 %n, ptr %f)
  ret i64 %r
}
