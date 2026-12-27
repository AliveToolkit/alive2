; ERROR: Source is more defined than target
; physical to local pointer, large type

declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)
declare i32 @g(ptr byval([12 x i8]) align 1) memory(argmem: read) willreturn

define i32 @src(i64 noundef %i) {
  %p = inttoptr i64 %i to ptr
  %a = alloca [12 x i8], align 1
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 12, i1 false)
  call void @llvm.memset.p0.i64(ptr %a, i8 0, i64 12, i1 false)
  %r = call i32 @g(ptr byval([12 x i8]) align 1 %p)
  ret i32 %r
}

define i32 @tgt(i64 noundef %i) {
  %p = inttoptr i64 %i to ptr
  %a = alloca [12 x i8], align 1
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 12, i1 false)
  call void @llvm.memset.p0.i64(ptr %a, i8 1, i64 12, i1 false)
  %r = call i32 @g(ptr byval([12 x i8]) align 1 %a)
  ret i32 %r
}
