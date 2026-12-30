; ERROR: Value mismatch

define i32 @src(ptr byval(ptr) %p) {
  store ptr %p, ptr %p
  ret i32 0
}

define i32 @tgt(ptr byval(ptr) %p) {
  store ptr %p, ptr %p
  ret i32 1
}
