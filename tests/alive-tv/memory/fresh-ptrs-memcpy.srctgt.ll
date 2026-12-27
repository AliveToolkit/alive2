; ERROR: Value mismatch
; memcpy changes the pointer stored in @a

declare void @free(ptr allocptr) allockind("free") nounwind willreturn
@a = global [4 x ptr] zeroinitializer
@b = global [4 x ptr] zeroinitializer
@d = global [4 x ptr] zeroinitializer
declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)
declare void @w()

define i8 @src() {
  %x = load ptr, ptr @a
  call void @llvm.memcpy.p0.p0.i64(ptr @a, ptr @b, i64 8, i1 false)
  %y = load ptr, ptr @a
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
  call void @llvm.memcpy.p0.p0.i64(ptr @a, ptr @b, i64 8, i1 false)
  %y = load ptr, ptr @a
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
