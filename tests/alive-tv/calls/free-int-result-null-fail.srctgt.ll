; ERROR: Value mismatch
declare i32 @my_free(ptr, ptr allocptr) allockind("free") "alloc-family"="my_alloc"

define i32 @src(ptr %heap) {
  %r = call i32 @my_free(ptr %heap, ptr null)
  ret i32 %r
}

define i32 @tgt(ptr %heap) {
  ret i32 0
}
