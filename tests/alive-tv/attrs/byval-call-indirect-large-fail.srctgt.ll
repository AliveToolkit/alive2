; ERROR: Source is more defined than target
; indirect call: byval as %f == @g, large type

declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)
declare void @llvm.assume(i1)
declare void @g(ptr byval([12 x i8]) align 1)

define void @src(ptr %f) {
  %a = alloca [12 x i8], align 1
  %c = icmp eq ptr %f, @g
  call void @llvm.assume(i1 %c)
  call void @llvm.memset.p0.i64(ptr %a, i8 0, i64 12, i1 false)
  call void %f(ptr %a)
  ret void
}

define void @tgt(ptr %f) {
  %a = alloca [12 x i8], align 1
  %c = icmp eq ptr %f, @g
  call void @llvm.assume(i1 %c)
  call void @llvm.memset.p0.i64(ptr %a, i8 1, i64 12, i1 false)
  call void %f(ptr %a)
  ret void
}
