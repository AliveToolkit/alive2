declare void @f() nounwind willreturn memory(none)
declare void @g() noreturn

define void @src() {
  %p = alloca ptr
  store ptr @f, ptr %p
  %fp = load ptr, ptr %p
  call void %fp()
  ret void
}

define void @tgt() {
  call void @f()
  ret void
}

define void @src1(ptr %p) {
  %c = icmp eq ptr %p, @g
  call void @llvm.assume(i1 %c)
  call void %p()
  ret void
}

define void @tgt1(ptr %p) {
  %c = icmp eq ptr %p, @g
  call void @llvm.assume(i1 %c)
  call void @g()
  unreachable
}
