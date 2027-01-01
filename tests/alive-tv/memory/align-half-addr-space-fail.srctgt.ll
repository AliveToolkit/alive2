; ERROR: Value mismatch
target datalayout = "e-p:16:16"

declare void @f(ptr)
declare ptr @aligned_alloc(i16 allocalign, i16) allockind("alloc,uninitialized,aligned") allocsize(1) "alloc-family"="malloc"

; a 0-sized allocation may succeed
define i1 @src(ptr %q) {
  store i8 0, ptr %q
  ret i1 true
}

define i1 @tgt(ptr %q) {
  store i8 0, ptr %q
  %p = call ptr @aligned_alloc(i16 -32768, i16 0)
  %c = icmp eq ptr %p, null
  ret i1 %c
}
