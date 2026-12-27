define i8 @src() {
  %p = alloca i8
  call void @llvm.lifetime.start.p0(ptr %p)
  store i8 1, ptr %p
  call void @llvm.lifetime.end.p0(ptr %p)
  call void @llvm.lifetime.start.p0(ptr %p)
  store i8 2, ptr %p
  %v = load i8, ptr %p
  call void @llvm.lifetime.end.p0(ptr %p)
  ret i8 %v
}

define i8 @tgt() {
  %p = alloca i8
  call void @llvm.lifetime.start.p0(ptr %p)
  store i8 1, ptr %p
  call void @llvm.lifetime.end.p0(ptr %p)
  call void @llvm.lifetime.start.p0(ptr %p)
  store i8 2, ptr %p
  call void @llvm.lifetime.end.p0(ptr %p)
  ret i8 1
}

declare void @llvm.lifetime.start.p0(ptr)
declare void @llvm.lifetime.end.p0(ptr)

; ERROR: Value mismatch
