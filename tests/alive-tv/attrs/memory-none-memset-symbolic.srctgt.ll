; ERROR: Value mismatch

define i1 @src(ptr %p, i64 %n) memory(none) {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 %n, i1 false)
  ret i1 false
}

define i1 @tgt(ptr %p, i64 %n) memory(none) {
  ret i1 true
}

declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)
