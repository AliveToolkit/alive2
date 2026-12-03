define i32 @src(i1 %c) {
entry:
  %p = alloca [2 x i32]
  call void @llvm.lifetime.start.p0(ptr %p)
  %q = getelementptr inbounds i8, ptr %p, i64 4
  store i32 11, ptr %q
  br i1 %c, label %restart, label %join

restart:
  call void @llvm.lifetime.end.p0(ptr %p)
  call void @llvm.lifetime.start.p0(ptr %p)
  br label %join

join:
  %v = load i32, ptr %q
  ret i32 %v
}

define i32 @tgt(i1 %c) {
entry:
  %p = alloca [2 x i32]
  call void @llvm.lifetime.start.p0(ptr %p)
  %q = getelementptr inbounds i8, ptr %p, i64 4
  store i32 11, ptr %q
  br i1 %c, label %restart, label %join

restart:
  call void @llvm.lifetime.end.p0(ptr %p)
  call void @llvm.lifetime.start.p0(ptr %p)
  br label %join

join:
  ret i32 22
}

declare void @llvm.lifetime.start.p0(ptr)
declare void @llvm.lifetime.end.p0(ptr)

; ERROR: Value mismatch
