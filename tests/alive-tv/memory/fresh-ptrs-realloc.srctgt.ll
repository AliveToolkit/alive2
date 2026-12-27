; ERROR: Value mismatch
; realloc copies non-local pointers to a local block

declare void @free(ptr allocptr) allockind("free") nounwind willreturn
@a = global ptr null
declare ptr @realloc(ptr allocptr, i64) allockind("realloc") allocsize(1)

define i8 @src() {
  %o = load ptr, ptr @a
  %r = call ptr @realloc(ptr %o, i64 16)
  %rn = icmp eq ptr %r, null
  br i1 %rn, label %null, label %cont
cont:
  %x = load ptr, ptr %r
  %r2 = getelementptr i8, ptr %r, i64 8
  %y = load ptr, ptr %r2
  %n0 = icmp eq ptr %x, null
  %n1 = icmp eq ptr %y, null
  %o1 = or i1 %n0, %n1
  br i1 %o1, label %null, label %nn
nn:
  call void @free(ptr %x)
  call void @free(ptr %y)
  ret i8 0
null:
  ret i8 0
}

define i8 @tgt() {
  %o = load ptr, ptr @a
  %r = call ptr @realloc(ptr %o, i64 16)
  %rn = icmp eq ptr %r, null
  br i1 %rn, label %null, label %cont
cont:
  %x = load ptr, ptr %r
  %r2 = getelementptr i8, ptr %r, i64 8
  %y = load ptr, ptr %r2
  %n0 = icmp eq ptr %x, null
  %n1 = icmp eq ptr %y, null
  %o1 = or i1 %n0, %n1
  br i1 %o1, label %null, label %nn
nn:
  call void @free(ptr %x)
  call void @free(ptr %y)
  ret i8 1
null:
  ret i8 0
}
