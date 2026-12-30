target triple = "x86_64-unknown-linux-gnu"

@str = constant [4 x i8] c"abc\00"

define void @src(ptr %f) {
  call i32 (ptr, ptr, ...) @fprintf(ptr %f, ptr @str)
  ret void
}

define void @tgt(ptr %f) {
  call i64 @fwrite(ptr @str, i64 2, i64 1, ptr %f)
  ret void
}

declare i32 @fprintf(ptr, ptr, ...)
declare i64 @fwrite(ptr, i64, i64, ptr)

; ERROR: Source is more defined than target
