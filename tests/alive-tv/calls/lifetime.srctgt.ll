define void @src() {
  %text = alloca i8, align 1

  call void @llvm.lifetime.start.p0(ptr %text)
  call void @llvm.lifetime.end.p0(ptr %text)

  call void @foo(ptr %text)
  ret void
}

define void @tgt() {
  %text = alloca i8, align 1

  call void @foo(ptr %text)
  ret void
}

declare void @foo(ptr)
declare void @llvm.lifetime.start.p0(ptr)
declare void @llvm.lifetime.end.p0(ptr)
