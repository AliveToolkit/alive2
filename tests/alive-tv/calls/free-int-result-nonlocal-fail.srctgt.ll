; ERROR: Value mismatch
; the family of %p is unknown
declare i32 @my_free(ptr, ptr allocptr) allockind("free") "alloc-family"="my_alloc"

define i32 @src(ptr %heap, ptr %p) {
  %r = call i32 @my_free(ptr %heap, ptr %p)
  ret i32 %r
}

define i32 @tgt(ptr %heap, ptr %p) {
  %r = call i32 @my_free(ptr %heap, ptr %p)
  ret i32 0
}
