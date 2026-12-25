; ERROR: Source is more defined than target

define void @src() {
  ret void
}

define void @tgt() {
  call void @llvm.memset.p0.i64(ptr align 4 poison, i8 3, i64 0, i1 false)
  ret void
}

declare void @llvm.memset.p0.i64(ptr, i8, i64, i1 immarg)
