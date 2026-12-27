; ERROR: Source is more defined than target
; large type; tgt's call differs from each of src's calls at a different offset

declare void @g(ptr byval([12 x i8])) memory(argmem: read, inaccessiblemem: write)
declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)

define void @src() {
  %a = alloca [12 x i8]
  %b = alloca [12 x i8]
  call void @llvm.memset.p0.i64(ptr %a, i8 0, i64 12, i1 false)
  call void @llvm.memset.p0.i64(ptr %b, i8 0, i64 12, i1 false)
  store i8 1, ptr %a
  %b11 = getelementptr i8, ptr %b, i64 11
  store i8 1, ptr %b11
  call void @g(ptr byval([12 x i8]) %a)
  call void @g(ptr byval([12 x i8]) %b)
  ret void
}

define void @tgt() {
  %a = alloca [12 x i8]
  call void @llvm.memset.p0.i64(ptr %a, i8 0, i64 12, i1 false)
  call void @g(ptr byval([12 x i8]) %a)
  call void @g(ptr byval([12 x i8]) %a)
  ret void
}
