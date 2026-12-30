; ERROR: Source is more defined than target
declare void @f() memory(none)

define void @src(ptr %p) {
  %c = icmp eq ptr %p, @f
  call void @llvm.assume(i1 %c)
  call void %p()
  ret void
}

define void @tgt(ptr %p) {
  call void @f() willreturn
  ret void
}
