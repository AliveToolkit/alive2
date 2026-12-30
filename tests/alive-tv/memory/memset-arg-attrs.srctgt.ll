define void @src(ptr %p, i64 %len) {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 range(i64 1, 3) %len, i1 false)
  ret void
}

define void @tgt(ptr %p, i64 %len) {
  store i8 0, ptr %p, align 1
  %off = sub i64 %len, 1
  %last = getelementptr inbounds i8, ptr %p, i64 %off
  store i8 0, ptr %last, align 1
  ret void
}

define void @src1(ptr %p, ptr %q, i64 %len) {
  call void @llvm.memcpy.p0.p0.i64(ptr %p, ptr %q, i64 range(i64 1, 2) %len, i1 false)
  ret void
}

define void @tgt1(ptr %p, ptr %q, i64 %len) {
  call void @llvm.memcpy.p0.p0.i64(ptr %p, ptr %q, i64 1, i1 false)
  ret void
}

define void @src2(ptr %p, ptr %q, i64 %len) {
  call void @llvm.memmove.p0.p0.i64(ptr %p, ptr %q, i64 range(i64 1, 2) %len, i1 false)
  ret void
}

define void @tgt2(ptr %p, ptr %q, i64 %len) {
  call void @llvm.memmove.p0.p0.i64(ptr %p, ptr %q, i64 1, i1 false)
  ret void
}

define i1 @src3(ptr %p, i8 %c) {
  call void @llvm.memset.p0.i64(ptr %p, i8 noundef %c, i64 1, i1 false)
  %f = freeze i8 %c
  %r = icmp eq i8 %f, %c
  ret i1 %r
}

define i1 @tgt3(ptr %p, i8 %c) {
  call void @llvm.memset.p0.i64(ptr %p, i8 noundef %c, i64 1, i1 false)
  ret i1 true
}
