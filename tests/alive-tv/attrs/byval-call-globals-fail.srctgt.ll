; ERROR: Source is more defined than target
; different contents, no stores

declare i32 @g(ptr byval(i32)) memory(argmem: read) willreturn
@a = constant i32 1
@b = constant i32 2

define i32 @src() {
  %r = call i32 @g(ptr byval(i32) @a)
  ret i32 %r
}

define i32 @tgt() {
  %r = call i32 @g(ptr byval(i32) @b)
  ret i32 %r
}
