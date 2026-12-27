; ERROR: Source is more defined than target
; tgt's call to @f refines all the calls in src, which return different values.
; The byte that differs depends on which one is picked.

declare noundef i8 @f(i8, i8) memory(none) willreturn nounwind
declare void @g(ptr byval([12 x i8]))

define void @src() {
  %x = call i8 @f(i8 poison, i8 poison)
  %y = call i8 @f(i8 1, i8 poison)
  %z = call i8 @f(i8 1, i8 1)
  %xy = icmp ne i8 %x, %y
  call void @llvm.assume(i1 %xy)
  %xz = icmp ne i8 %x, %z
  call void @llvm.assume(i1 %xz)
  %yz = icmp ne i8 %y, %z
  call void @llvm.assume(i1 %yz)
  %xlt = icmp ult i8 %x, 12
  call void @llvm.assume(i1 %xlt)
  %ylt = icmp ult i8 %y, 12
  call void @llvm.assume(i1 %ylt)
  %zlt = icmp ult i8 %z, 12
  call void @llvm.assume(i1 %zlt)
  %a = alloca [12 x i8], align 1
  call void @llvm.memset.p0.i64(ptr %a, i8 0, i64 12, i1 false)
  call void @g(ptr byval([12 x i8]) %a)
  ret void
}

define void @tgt() {
  %x = call i8 @f(i8 1, i8 1)
  %a = alloca [12 x i8], align 1
  call void @llvm.memset.p0.i64(ptr %a, i8 0, i64 12, i1 false)
  %p = getelementptr i8, ptr %a, i8 %x
  store i8 1, ptr %p, align 1
  call void @g(ptr byval([12 x i8]) %a)
  ret void
}

declare void @llvm.assume(i1)
declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)
