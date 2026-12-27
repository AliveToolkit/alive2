; ERROR: Value mismatch
; %x and %y may point to different blocks, neither being @a, @b, or null

declare void @free(ptr allocptr) allockind("free") nounwind willreturn
@a = global ptr null
@b = global ptr null
@c = global ptr null

define i8 @src(i1 %c) {
  %s = select i1 %c, ptr @a, ptr @b
  %q = load ptr, ptr %s
  %x = load ptr, ptr @a
  %y = load ptr, ptr @b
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

define i8 @tgt(i1 %c) {
  %s = select i1 %c, ptr @a, ptr @b
  %q = load ptr, ptr %s
  %x = load ptr, ptr @a
  %y = load ptr, ptr @b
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
