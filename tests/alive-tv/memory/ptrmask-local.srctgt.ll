define i8 @src(i8 %x) {
  ret i8 %x
}

define i8 @tgt(i8 %x) {
  %s = alloca [64 x i8], align 16
  call void @llvm.memset.p0.i64(ptr %s, i8 %x, i64 64, i1 false)
  %p = getelementptr i8, ptr %s, i64 32
  %m = call ptr @llvm.ptrmask.p0.i64(ptr %p, i64 -32)
  %r = load i8, ptr %m
  ret i8 %r
}

declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)
declare ptr @llvm.ptrmask.p0.i64(ptr, i64)
