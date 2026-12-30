; ERROR: Target is more poisonous than source
; the result may not be poison, even if other arguments are
declare noalias ptr @other_alloc(i32) allockind("alloc,uninitialized") allocsize(0) "alloc-family"="other"
declare i32 @my_free(ptr, ptr allocptr) allockind("free") "alloc-family"="my_alloc"

define i32 @src() {
  %p = call nonnull ptr @other_alloc(i32 16)
  %r = call i32 @my_free(ptr poison, ptr %p)
  ret i32 %r
}

define i32 @tgt() {
  ret i32 poison
}
