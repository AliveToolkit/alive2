; ERROR: Source is more defined than target
; explicit align in the call

declare i32 @g(ptr byval(i32)) memory(argmem: read) willreturn

define i32 @src() {
  %a = alloca i64, align 8
  store i64 0, ptr %a, align 8
  %p = getelementptr i8, ptr %a, i64 1
  %r = call i32 @g(ptr byval(i32) align 1 %p)
  ret i32 %r
}

define i32 @tgt() {
  %a = alloca i64, align 8
  store i64 -1, ptr %a, align 8
  %p = getelementptr i8, ptr %a, i64 1
  %r = call i32 @g(ptr byval(i32) align 1 %p)
  ret i32 %r
}
