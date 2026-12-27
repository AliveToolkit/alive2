define i32 @src(ptr %p, ptr %q) {
  ret i32 0
}

define i32 @tgt(ptr %p, ptr %q) memory(none) {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 0, i1 false)
  call void @llvm.memcpy.p0.p0.i64(ptr %p, ptr %q, i64 0, i1 false)
  call void @memset_pattern4(ptr %p, ptr poison, i64 0)
  %r = call i32 @memcmp(ptr %p, ptr %q, i64 0)
  ret i32 %r
}

declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)
declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)
declare void @memset_pattern4(ptr, ptr, i64)
declare i32 @memcmp(ptr, ptr, i64)
