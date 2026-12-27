; ERROR: Mismatch in memory
; tgt's call to @f refines all the calls in src, which return different values.
; The byte that differs depends on which one is picked.

declare noundef i8 @f(i8, i8) memory(none) willreturn nounwind

define void @src(ptr %p) {
  %x = call i8 @f(i8 poison, i8 poison)
  %y = call i8 @f(i8 1, i8 poison)
  %z = call i8 @f(i8 1, i8 1)
  %xy = icmp ne i8 %x, %y
  call void @llvm.assume(i1 %xy)
  %xz = icmp ne i8 %x, %z
  call void @llvm.assume(i1 %xz)
  %yz = icmp ne i8 %y, %z
  call void @llvm.assume(i1 %yz)
  %xl = icmp ult i8 %x, 4
  call void @llvm.assume(i1 %xl)
  %yl = icmp ult i8 %y, 4
  call void @llvm.assume(i1 %yl)
  %zl = icmp ult i8 %z, 4
  call void @llvm.assume(i1 %zl)
  store i32 0, ptr %p, align 1
  ret void
}

define void @tgt(ptr %p) {
  %x = call i8 @f(i8 1, i8 1)
  store i32 0, ptr %p, align 1
  %q = getelementptr i8, ptr %p, i8 %x
  store i8 1, ptr %q, align 1
  ret void
}

declare void @llvm.assume(i1)
