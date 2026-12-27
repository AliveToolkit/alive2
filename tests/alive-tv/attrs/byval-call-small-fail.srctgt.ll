; ERROR: Source is more defined than target
; type smaller than the store

declare i32 @g(ptr byval(i8)) memory(argmem: read) willreturn

define i32 @src() {
  %p = alloca i32
  store i32 1, ptr %p
  %r = call i32 @g(ptr byval(i8) %p)
  ret i32 %r
}

define i32 @tgt() {
  %p = alloca i32
  store i32 2, ptr %p
  %r = call i32 @g(ptr byval(i8) %p)
  ret i32 %r
}
