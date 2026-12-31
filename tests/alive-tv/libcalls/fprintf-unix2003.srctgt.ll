target datalayout = "e-p:32:32:32-i64:32:64-f80:128:128-n8:16:32-S128"
target triple = "i386-apple-macosx10.7.2"

@.str = private constant [6 x i8] c"Hello\00"
declare i32 @fprintf(ptr, ptr, ...)
declare i32 @"fwrite$UNIX2003"(ptr, i32, i32, ptr)

define void @src(ptr %f) {
  %call = call i32 (ptr, ptr, ...) @fprintf(ptr %f, ptr @.str)
  ret void
}

define void @tgt(ptr %f) {
  %call = call i32 @"fwrite$UNIX2003"(ptr @.str, i32 5, i32 1, ptr %f)
  ret void
}
