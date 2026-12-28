; ERROR: Source is more defined than target
; large type, last byte differs

declare void @g(ptr byval([4096 x i8]))
declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)

define void @src(ptr %p) {
  %t = alloca [4096 x i8]
  call void @llvm.memcpy.p0.p0.i64(ptr %t, ptr %p, i64 4096, i1 false)
  call void @g(ptr byval([4096 x i8]) %t)
  ret void
}

define void @tgt(ptr %p) {
  %t = alloca [4096 x i8]
  call void @llvm.memcpy.p0.p0.i64(ptr %t, ptr %p, i64 4096, i1 false)
  %q = getelementptr i8, ptr %t, i64 4095
  store i8 3, ptr %q
  call void @g(ptr byval([4096 x i8]) %t)
  ret void
}
