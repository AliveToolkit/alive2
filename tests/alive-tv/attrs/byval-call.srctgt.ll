declare i32 @g1(ptr byval(i64))
declare i32 @g2(ptr byval(i32)) memory(none)
declare void @g3(ptr byval(i32)) memory(argmem: write)
declare i32 @g4(ptr byval(i32) readnone) willreturn nounwind
declare i32 @g5(ptr byval(i32)) memory(argmem: read) willreturn
declare i32 @g6(ptr byval([2 x i8]) align 1) memory(argmem: read) willreturn
declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)
declare i32 @g7(ptr byval([12 x i8]) align 1) memory(argmem: read) willreturn
declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)
declare void @g8(ptr byval([4096 x i8]))
declare void @g9(ptr byval(i32))
declare void @g10(ptr byval([12 x i8]) align 1)
declare void @llvm.assume(i1)

; the contents matter, not the pointer
define i32 @src() {
  %p = alloca i64
  %q = alloca i64
  store i32 1, ptr %p
  store i32 1, ptr %q
  %r = call i32 @g1(ptr byval(i64) %p)
  ret i32 %r
}

define i32 @tgt() {
  %p = alloca i64
  %q = alloca i64
  store i32 1, ptr %p
  store i64 1, ptr %q
  %r = call i32 @g1(ptr byval(i64) %q)
  ret i32 %r
}

; the callee can't read the contents
define i32 @src1(ptr %p) {
  store i32 1, ptr %p
  %r = call i32 @g2(ptr byval(i32) %p)
  ret i32 %r
}
define i32 @tgt1(ptr %p) {
  store i32 1, ptr %p
  %r = call i32 @g2(ptr byval(i32) %p)
  ret i32 %r
}

; the callee can't read the contents
define void @src2(ptr %p) {
  store i32 1, ptr %p
  call void @g3(ptr byval(i32) %p)
  ret void
}
define void @tgt2(ptr %p) {
  store i32 1, ptr %p
  call void @g3(ptr byval(i32) %p)
  ret void
}

; the callee can't read the contents
define i32 @src3() {
  %p = alloca i32
  store i32 1, ptr %p
  %r = call i32 @g4(ptr byval(i32) readnone %p)
  ret i32 %r
}
define i32 @tgt3() {
  %p = alloca i32
  store i32 2, ptr %p
  %r = call i32 @g4(ptr byval(i32) readnone %p)
  ret i32 %r
}

; logical or physical pointer
define i32 @src4(i64 noundef %i, ptr noundef %q, i1 noundef %c) {
  %p0 = inttoptr i64 %i to ptr
  %p = select i1 %c, ptr %p0, ptr %q
  store i32 1, ptr %p
  %r = call i32 @g5(ptr byval(i32) %p)
  ret i32 %r
}
define i32 @tgt4(i64 noundef %i, ptr noundef %q, i1 noundef %c) {
  %p0 = inttoptr i64 %i to ptr
  %p = select i1 %c, ptr %p0, ptr %q
  store i32 1, ptr %p
  %r = call i32 @g5(ptr byval(i32) %p)
  ret i32 %r
}

; physical to local pointer
define i32 @src5(i64 noundef %i) {
  %p = inttoptr i64 %i to ptr
  %a = alloca [2 x i8], align 1
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 2, i1 false)
  call void @llvm.memset.p0.i64(ptr %a, i8 0, i64 2, i1 false)
  %r = call i32 @g6(ptr byval([2 x i8]) align 1 %p)
  ret i32 %r
}
define i32 @tgt5(i64 noundef %i) {
  %p = inttoptr i64 %i to ptr
  %a = alloca [2 x i8], align 1
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 2, i1 false)
  call void @llvm.memset.p0.i64(ptr %a, i8 0, i64 2, i1 false)
  %r = call i32 @g6(ptr byval([2 x i8]) align 1 %a)
  ret i32 %r
}

; physical to local pointer, large type
define i32 @src6(i64 noundef %i) {
  %p = inttoptr i64 %i to ptr
  %a = alloca [12 x i8], align 1
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 12, i1 false)
  call void @llvm.memset.p0.i64(ptr %a, i8 0, i64 12, i1 false)
  %r = call i32 @g7(ptr byval([12 x i8]) align 1 %p)
  ret i32 %r
}
define i32 @tgt6(i64 noundef %i) {
  %p = inttoptr i64 %i to ptr
  %a = alloca [12 x i8], align 1
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 12, i1 false)
  call void @llvm.memset.p0.i64(ptr %a, i8 0, i64 12, i1 false)
  %r = call i32 @g7(ptr byval([12 x i8]) align 1 %a)
  ret i32 %r
}

; large type
define void @src7(ptr %p) {
  %t = alloca [4096 x i8]
  call void @llvm.memcpy.p0.p0.i64(ptr %t, ptr %p, i64 4096, i1 false)
  call void @g8(ptr byval([4096 x i8]) %t)
  ret void
}
define void @tgt7(ptr %p) {
  %t = alloca [4096 x i8]
  call void @llvm.memcpy.p0.p0.i64(ptr %t, ptr %p, i64 4096, i1 false)
  call void @g8(ptr byval([4096 x i8]) %p)
  ret void
}

; indirect call: only byval if %f == @g9
define void @src8(ptr %f, ptr %p) {
  %c = icmp eq ptr %f, @g9
  store i32 1, ptr %p
  call void %f(ptr %p)
  ret void
}
define void @tgt8(ptr %f, ptr %p) {
  store i32 1, ptr %p
  %c = icmp eq ptr %f, @g9
  br i1 %c, label %direct, label %indirect
direct:
  call void @g9(ptr byval(i32) %p)
  ret void
indirect:
  call void %f(ptr %p)
  ret void
}

; indirect call: only byval if %f == @g10, large type
define void @src9(ptr %f) {
  %a = alloca [12 x i8], align 1
  %c = icmp eq ptr %f, @g10
  call void @llvm.assume(i1 %c)
  call void @llvm.memset.p0.i64(ptr %a, i8 0, i64 12, i1 false)
  call void %f(ptr %a)
  ret void
}
define void @tgt9(ptr %f) {
  %a = alloca [12 x i8], align 1
  %c = icmp eq ptr %f, @g10
  call void @llvm.assume(i1 %c)
  call void @llvm.memset.p0.i64(ptr %a, i8 0, i64 12, i1 false)
  call void %f(ptr %a)
  ret void
}

; large type: %p is known to be dereferenceable
define void @src10(ptr %p) {
  call void @g8(ptr byval([4096 x i8]) %p)
  ret void
}
define void @tgt10(ptr %p) {
  %q = getelementptr i8, ptr %p, i64 8
  %v = load ptr, ptr %q, align 1
  call void @g8(ptr byval([4096 x i8]) %p)
  ret void
}
