define void @src() {
  ret void
}

define void @tgt() {
  %p = alloca i8, i64 16, align 16
  tail call void @llvm.memset.p0.i64(ptr %p, i8 3, i64 0, i1 false)
  ret void
}

declare void @llvm.memset.p0.i64(ptr, i8, i64, i1 immarg)
