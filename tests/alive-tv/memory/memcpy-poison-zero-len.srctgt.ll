; memcpy/memmove with len 0 is a no-op, even if the pointers are poison

define void @src() {
  ret void
}

define void @tgt() {
  call void @llvm.memcpy.p0.p0.i64(ptr poison, ptr poison, i64 0, i1 false)
  call void @llvm.memmove.p0.p0.i64(ptr poison, ptr poison, i64 0, i1 false)
  ret void
}

declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)
declare void @llvm.memmove.p0.p0.i64(ptr, ptr, i64, i1)
