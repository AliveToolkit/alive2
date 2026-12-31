; ERROR: Target is more poisonous than source
; the result may be poison
declare noalias ptr @other_alloc(i32) allockind("alloc,uninitialized") allocsize(0) "alloc-family"="other"
declare i32 @my_free(ptr, ptr allocptr) allockind("free") "alloc-family"="my_alloc"

define i32 @src(ptr %heap) {
  %p = call nonnull ptr @other_alloc(i32 16)
  %r = call i32 @my_free(ptr %heap, ptr %p)
  %f = freeze i32 %r
  ret i32 %f
}

define i32 @tgt(ptr %heap) {
  %p = call nonnull ptr @other_alloc(i32 16)
  %r = call i32 @my_free(ptr %heap, ptr %p)
  ret i32 %r
}
