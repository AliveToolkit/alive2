; ERROR: Source is more defined than target

define void @src(ptr %p, i64 %len) {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 %len, i1 false)
  ret void
}

define void @tgt(ptr %p, i64 %len) {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 range(i64 1, 3) %len, i1 false)
  ret void
}
