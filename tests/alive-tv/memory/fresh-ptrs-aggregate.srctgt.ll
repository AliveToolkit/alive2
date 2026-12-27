; ERROR: Value mismatch
; the 2nd load returns one extra pointer

declare void @free(ptr allocptr) allockind("free") nounwind willreturn
@a = global [4 x ptr] zeroinitializer
@b = global [4 x ptr] zeroinitializer
@d = global [4 x ptr] zeroinitializer

define i8 @src() {
  %x = load ptr, ptr @a
  %s = load {ptr, ptr}, ptr @a
  %y = extractvalue {ptr, ptr} %s, 1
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
  %x = load ptr, ptr @a
  %s = load {ptr, ptr}, ptr @a
  %y = extractvalue {ptr, ptr} %s, 1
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
