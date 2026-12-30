; CHECK: 11 correct transformations
; CHECK: 0 incorrect transformations

declare void @f(ptr)
declare void @f_agg({ i64, ptr })
declare void @f_noret(ptr) noreturn
declare void @f_none(ptr) memory(none)
declare void @f_byval(ptr byval(i32))
declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)
declare i32 @memcmp(ptr, ptr, i64)

define void @src(ptr %p) {
  call void @f(ptr %p)
  ret void
}

define void @tgt(ptr %p) {
  tail call void @f(ptr %p)
  ret void
}

define i32 @src2(ptr %p, i32 %x) {
  %a = alloca i32
  store i32 %x, ptr %a
  call void @f(ptr %p)
  %v = load i32, ptr %a
  ret i32 %v
}

define i32 @tgt2(ptr %p, i32 %x) {
  %a = alloca i32
  store i32 %x, ptr %a
  tail call void @f(ptr %p)
  %v = load i32, ptr %a
  ret i32 %v
}

define void @src3(i64 %x) {
  %s0 = insertvalue { i64, ptr } poison, i64 %x, 0
  call void @f_agg({ i64, ptr } %s0)
  ret void
}

define void @tgt3(i64 %x) {
  %s0 = insertvalue { i64, ptr } poison, i64 %x, 0
  tail call void @f_agg({ i64, ptr } %s0)
  ret void
}

define void @src4() {
  call void @f_noret(ptr poison)
  unreachable
}

define void @tgt4() {
  tail call void @f_noret(ptr poison)
  unreachable
}

define void @src5() {
  %a = alloca i32
  call void @f_none(ptr %a)
  ret void
}

define void @tgt5() {
  %a = alloca i32
  tail call void @f_none(ptr %a)
  ret void
}

define void @src6() {
  %a = alloca i32
  call void @f(ptr readnone %a)
  ret void
}

define void @tgt6() {
  %a = alloca i32
  tail call void @f(ptr readnone %a)
  ret void
}

define void @src7() {
  %a = alloca i32
  call void @f_byval(ptr byval(i32) %a)
  ret void
}

define void @tgt7() {
  %a = alloca i32
  tail call void @f_byval(ptr byval(i32) %a)
  ret void
}

define i32 @src8(ptr %p) {
  %a = alloca i8
  call void @llvm.memcpy.p0.p0.i64(ptr %a, ptr %p, i64 0, i1 false)
  %r = call i32 @memcmp(ptr %a, ptr %p, i64 0)
  ret i32 %r
}

define i32 @tgt8(ptr %p) {
  %a = alloca i8
  tail call void @llvm.memcpy.p0.p0.i64(ptr %a, ptr %p, i64 0, i1 false)
  %r = tail call i32 @memcmp(ptr %a, ptr %p, i64 0)
  ret i32 %r
}

define void @src9(ptr %fp, ptr %p) {
  call void %fp(ptr %p)
  ret void
}

define void @tgt9(ptr %fp, ptr %p) {
  tail call void %fp(ptr %p)
  ret void
}

define void @src10(ptr %fp) {
  %c = icmp eq ptr %fp, @f_none
  br i1 %c, label %call, label %exit
call:
  %a = alloca i32
  call void %fp(ptr %a)
  ret void
exit:
  ret void
}

define void @tgt10(ptr %fp) {
  %c = icmp eq ptr %fp, @f_none
  br i1 %c, label %call, label %exit
call:
  %a = alloca i32
  tail call void %fp(ptr %a)
  ret void
exit:
  ret void
}

define void @src11(ptr %fp) {
  %c = icmp eq ptr %fp, @f_none
  br i1 %c, label %call, label %exit
call:
  %a = alloca i32
  call void %fp(ptr %a)
  ret void
exit:
  ret void
}

define void @tgt11(ptr %fp) {
  %c = icmp eq ptr %fp, @f_none
  br i1 %c, label %call, label %exit
call:
  %a = alloca i32
  tail call void @f_none(ptr %a)
  ret void
exit:
  ret void
}
