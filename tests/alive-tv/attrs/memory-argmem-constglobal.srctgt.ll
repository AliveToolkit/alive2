; Reading a constant global is allowed under memory(argmem: read). The
; ptrtoint of null adds a null block, so null + @g give a 1-bit bid and the
; empty writable-global range used to wrap around and cover @g.

@g = external constant i32

define i32 @src() {
  %v = load i32, ptr @g
  %i = ptrtoint ptr null to i64
  %t = trunc i64 %i to i32
  %r = or i32 %v, %t
  ret i32 %r
}

define i32 @tgt() memory(argmem: read) {
  %v = load i32, ptr @g
  %i = ptrtoint ptr null to i64
  %t = trunc i64 %i to i32
  %r = or i32 %v, %t
  ret i32 %r
}
