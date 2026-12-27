; ERROR: Source is more defined than target
; size is not a multiple of the store's

%s = type <{ i32, i16 }>
declare i32 @g(ptr byval(%s)) memory(argmem: read) willreturn

define i32 @src() {
  %p = alloca [2 x i32]
  store [2 x i32] [i32 1, i32 2], ptr %p
  %r = call i32 @g(ptr byval(%s) %p)
  ret i32 %r
}

define i32 @tgt() {
  %p = alloca [2 x i32]
  store [2 x i32] [i32 1, i32 3], ptr %p
  %r = call i32 @g(ptr byval(%s) %p)
  ret i32 %r
}
