; ERROR: Value mismatch
; different contents

%s = type <{ i32, i16 }>
declare noundef i32 @g(ptr byval(i32)) memory(argmem: read) willreturn

define i32 @src() {
  %p = alloca i32
  %q = alloca i32
  store i32 1, ptr %p
  store i32 2, ptr %q
  %r = call i32 @g(ptr byval(i32) %p)
  %s = call i32 @g(ptr byval(i32) %q)
  ret i32 %r
}

define i32 @tgt() {
  %p = alloca i32
  %q = alloca i32
  store i32 1, ptr %p
  store i32 2, ptr %q
  %r = call i32 @g(ptr byval(i32) %q)
  %s = call i32 @g(ptr byval(i32) %p)
  ret i32 %r
}
