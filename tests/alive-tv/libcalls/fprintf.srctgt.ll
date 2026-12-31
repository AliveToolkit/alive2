target triple = "x86_64-unknown-linux-gnu"

@str = constant [4 x i8] c"abc\00"
@chr = constant [2 x i8] c"a\00"
@empty = constant [1 x i8] c"\00"

define void @src1(ptr %f) {
  call i32 (ptr, ptr, ...) @fprintf(ptr %f, ptr @str)
  ret void
}

define void @tgt1(ptr %f) {
  call i64 @fwrite(ptr @str, i64 3, i64 1, ptr %f)
  ret void
}

define void @src2(ptr %f) {
  call i32 (ptr, ptr, ...) @fprintf(ptr %f, ptr @chr)
  ret void
}

define void @tgt2(ptr %f) {
  call i32 @fputc(i32 97, ptr %f)
  ret void
}

define void @src3(ptr %f) {
  call i32 (ptr, ptr, ...) @fprintf(ptr %f, ptr @empty)
  ret void
}

define void @tgt3(ptr %f) {
  ret void
}

; LLVM sign-extends the char
define void @src4(ptr %p, ptr %f) {
  call i64 @fwrite(ptr %p, i64 1, i64 1, ptr %f)
  ret void
}

define void @tgt4(ptr %p, ptr %f) {
  %c = load i8, ptr %p
  %i = sext i8 %c to i32
  call i32 @fputc(i32 %i, ptr %f)
  ret void
}

declare i32 @fprintf(ptr, ptr, ...)
declare i64 @fwrite(ptr, i64, i64, ptr)
declare i32 @fputc(i32, ptr)
