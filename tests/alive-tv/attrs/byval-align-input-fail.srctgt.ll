; ERROR: Value mismatch
; explicit align in the function argument



define i64 @src(ptr byval(i32) align 1 %p) {
  %i = ptrtoint ptr %p to i64
  %r = and i64 %i, 3
  ret i64 %r
}

define i64 @tgt(ptr byval(i32) align 1 %p) {
  ret i64 0
}
