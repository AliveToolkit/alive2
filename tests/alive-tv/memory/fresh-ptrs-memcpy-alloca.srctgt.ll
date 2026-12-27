; ERROR: Value mismatch
; %x is a non-local pointer loaded from a local block

declare void @free(ptr allocptr) allockind("free") nounwind willreturn
@a = global ptr null
@b = global ptr null
@c = global ptr null
declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)

define i8 @src() {
  %l = alloca ptr
  call void @llvm.memcpy.p0.p0.i64(ptr %l, ptr @a, i64 8, i1 false)
  %x = load ptr, ptr %l
  %n0 = icmp eq ptr %x, null
  br i1 %n0, label %null, label %nn
nn:
  call void @free(ptr %x)
  ret i8 0
null:
  ret i8 0
}

define i8 @tgt() {
  %l = alloca ptr
  call void @llvm.memcpy.p0.p0.i64(ptr %l, ptr @a, i64 8, i1 false)
  %x = load ptr, ptr %l
  %n0 = icmp eq ptr %x, null
  br i1 %n0, label %null, label %nn
nn:
  call void @free(ptr %x)
  ret i8 1
null:
  ret i8 0
}
