; ERROR: Source is more defined than target
; unaligned

declare i32 @g(ptr byval([4 x i8]) align 1) memory(argmem: read) willreturn

define i32 @src() {
  %a = alloca i64
  store i64 0, ptr %a
  %p = getelementptr i8, ptr %a, i64 1
  %r = call i32 @g(ptr byval([4 x i8]) align 1 %p)
  ret i32 %r
}

define i32 @tgt() {
  %a = alloca i64
  store i64 4294967296, ptr %a, align 8
  %p = getelementptr i8, ptr %a, i64 1
  %r = call i32 @g(ptr byval([4 x i8]) align 1 %p)
  ret i32 %r
}
