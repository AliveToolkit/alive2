%S = type { [80 x i8], i16 }

define i16 @src(i1 %c1, i1 %c2) {
entry:
  %s = alloca %S, align 8
  call void @llvm.lifetime.start.p0(ptr %s)
  %p = getelementptr inbounds i8, ptr %s, i64 80
  br i1 %c1, label %a, label %mid

a:
  store i16 11, ptr %p, align 2
  br label %mid

mid:
  call void @llvm.lifetime.end.p0(ptr %s)
  call void @llvm.lifetime.start.p0(ptr %s)
  br i1 %c2, label %b, label %join

b:
  store i16 22, ptr %p, align 2
  br label %join

join:
  %v = load i16, ptr %p, align 2
  ret i16 %v
}

define i16 @tgt(i1 %c1, i1 %c2) {
entry:
  %s = alloca %S, align 8
  call void @llvm.lifetime.start.p0(ptr %s)
  %p = getelementptr inbounds i8, ptr %s, i64 80
  br i1 %c1, label %a, label %mid

a:
  store i16 11, ptr %p, align 2
  br label %mid

mid:
  call void @llvm.lifetime.end.p0(ptr %s)
  call void @llvm.lifetime.start.p0(ptr %s)
  br i1 %c2, label %b, label %join

b:
  store i16 22, ptr %p, align 2
  br label %join

join:
  ret i16 22
}

declare void @llvm.lifetime.start.p0(ptr)
declare void @llvm.lifetime.end.p0(ptr)
