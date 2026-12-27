; ERROR: Source is more defined than target
; different contents, no stores, pointers

declare i32 @g(ptr byval(ptr)) memory(argmem: read) willreturn

define i32 @src(ptr %a, ptr %b) {
  %x = load ptr, ptr %a
  %y = load ptr, ptr %b
  %r = call i32 @g(ptr byval(ptr) %a)
  ret i32 %r
}

define i32 @tgt(ptr %a, ptr %b) {
  %x = load ptr, ptr %a
  %y = load ptr, ptr %b
  %r = call i32 @g(ptr byval(ptr) %b)
  ret i32 %r
}
