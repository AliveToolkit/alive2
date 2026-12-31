declare noalias ptr @my_alloc(ptr, i32) allockind("alloc,uninitialized") allocsize(1) "alloc-family"="my_alloc"
declare noalias ptr @my_realloc(ptr, ptr allocptr, i32) allockind("realloc") allocsize(2) "alloc-family"="my_alloc"
declare i32 @my_free(ptr, ptr allocptr) allockind("free") "alloc-family"="my_alloc"

define i32 @src(ptr %heap) {
  %p = call ptr @my_alloc(ptr %heap, i32 16)
  %c = icmp eq ptr %p, null
  br i1 %c, label %null, label %nonnull

null:
  ret i32 0

nonnull:
  store i32 1, ptr %p, align 4
  %r = call i32 @my_free(ptr %heap, ptr %p)
  ret i32 %r
}

define i32 @tgt(ptr %heap) {
  ret i32 0
}

define i32 @src1(ptr %heap) {
  %unused = call i32 @my_free(ptr %heap, ptr null)
  %used = call i32 @my_free(ptr %heap, ptr null)
  ret i32 %used
}

define i32 @tgt1(ptr %heap) {
  %used = call i32 @my_free(ptr %heap, ptr null)
  ret i32 %used
}

define i32 @src2(ptr %heap) {
  %p = call nonnull ptr @my_alloc(ptr %heap, i32 16)
  %q = call nonnull ptr @my_realloc(ptr %heap, ptr %p, i32 32)
  %r = call i32 @my_free(ptr %heap, ptr %q)
  ret i32 %r
}

define i32 @tgt2(ptr %heap) {
  ret i32 0
}

define i32 @src3(ptr %heap, ptr %p) {
  %x = add i32 0, 0
  %r = call i32 @my_free(ptr %heap, ptr %p)
  %s = add i32 %r, %x
  ret i32 %s
}

define i32 @tgt3(ptr %heap, ptr %p) {
  %r = call i32 @my_free(ptr %heap, ptr %p)
  ret i32 %r
}

; neither has a family
declare noalias ptr @no_family_alloc(i32) allockind("alloc,uninitialized") allocsize(0)
declare i32 @no_family_free(ptr allocptr) allockind("free")

define i32 @src4() {
  %p = call nonnull ptr @no_family_alloc(i32 16)
  %r = call i32 @no_family_free(ptr %p)
  ret i32 %r
}

define i32 @tgt4() {
  ret i32 0
}
