; ERROR: Value mismatch
; if we go through %B, all of %x, %y, and %z may be different

declare void @free(ptr allocptr) allockind("free") nounwind willreturn
@a = global [4 x ptr] zeroinitializer
@b = global [4 x ptr] zeroinitializer
@d = global [4 x ptr] zeroinitializer

define i8 @src(i1 %c) {
  br i1 %c, label %B, label %A
A:
  %a1 = load ptr, ptr @a
  br label %M
B:
  %b1 = load ptr, ptr @b
  %d1 = load ptr, ptr @d
  br label %M
M:
  %y = phi ptr [null, %A], [%b1, %B]
  %z = phi ptr [null, %A], [%d1, %B]
  %x = load ptr, ptr @a
  %n0 = icmp eq ptr %x, null
  %n1 = icmp eq ptr %y, null
  %o1 = or i1 %n0, %n1
  %n2 = icmp eq ptr %z, null
  %o2 = or i1 %o1, %n2
  br i1 %o2, label %null, label %nn
nn:
  call void @free(ptr %x)
  call void @free(ptr %y)
  call void @free(ptr %z)
  ret i8 0
null:
  ret i8 0
}

define i8 @tgt(i1 %c) {
  br i1 %c, label %B, label %A
A:
  %a1 = load ptr, ptr @a
  br label %M
B:
  %b1 = load ptr, ptr @b
  %d1 = load ptr, ptr @d
  br label %M
M:
  %y = phi ptr [null, %A], [%b1, %B]
  %z = phi ptr [null, %A], [%d1, %B]
  %x = load ptr, ptr @a
  %n0 = icmp eq ptr %x, null
  %n1 = icmp eq ptr %y, null
  %o1 = or i1 %n0, %n1
  %n2 = icmp eq ptr %z, null
  %o2 = or i1 %o1, %n2
  br i1 %o2, label %null, label %nn
nn:
  call void @free(ptr %x)
  call void @free(ptr %y)
  call void @free(ptr %z)
  ret i8 1
null:
  ret i8 0
}
