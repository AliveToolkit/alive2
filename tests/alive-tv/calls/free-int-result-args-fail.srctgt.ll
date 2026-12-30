; ERROR: Value mismatch
; the result may depend on all the arguments
declare i32 @my_free(ptr, ptr allocptr) allockind("free") "alloc-family"="my_alloc"

define i1 @src(ptr %h1, ptr %h2) {
  %a = call i32 @my_free(ptr %h1, ptr null)
  %b = call i32 @my_free(ptr %h2, ptr null)
  %c = icmp eq i32 %a, %b
  ret i1 %c
}

define i1 @tgt(ptr %h1, ptr %h2) {
  ret i1 true
}
