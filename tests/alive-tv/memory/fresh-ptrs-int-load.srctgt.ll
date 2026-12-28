; ERROR: Value mismatch
; the integer load must not hide the pointer load

declare void @free(ptr allocptr) allockind("free") nounwind willreturn
@a = global [4 x ptr] zeroinitializer
@b = global [4 x ptr] zeroinitializer
@d = global [4 x ptr] zeroinitializer

define i8 @src() {
  %i = load i64, ptr @a
  %x = load ptr, ptr @a
  %n0 = icmp eq ptr %x, null
  br i1 %n0, label %null, label %nn
nn:
  call void @free(ptr %x)
  ret i8 0
null:
  ret i8 0
}

define i8 @tgt() {
  %i = load i64, ptr @a
  %x = load ptr, ptr @a
  %n0 = icmp eq ptr %x, null
  br i1 %n0, label %null, label %nn
nn:
  call void @free(ptr %x)
  ret i8 1
null:
  ret i8 0
}
