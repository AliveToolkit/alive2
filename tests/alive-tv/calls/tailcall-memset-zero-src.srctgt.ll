; ERROR: Value mismatch

define i32 @src(i64 noundef %n) {
  %p = alloca i8, i64 16, align 16
  tail call void @llvm.memset.p0.i64(ptr %p, i8 3, i64 %n, i1 false)
  ret i32 0
}

define i32 @tgt(i64 noundef %n) {
  ret i32 1
}

declare void @llvm.memset.p0.i64(ptr, i8, i64, i1 immarg)
