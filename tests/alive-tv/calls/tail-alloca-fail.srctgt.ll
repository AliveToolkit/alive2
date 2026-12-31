; ERROR: Source is more defined than target
; CHECK: 0 correct transformations
; CHECK: 11 incorrect transformations

declare void @f(ptr)
declare void @f_none(ptr) memory(none)
declare void @f_ro_noret(ptr readonly) noreturn
declare void @f_agg({ i64, ptr })
declare ptr @reserve(i64, ptr) allocsize(0)

define void @src() {
  %a = alloca i32
  call void @f(ptr %a)
  ret void
}

define void @tgt() {
  %a = alloca i32
  tail call void @f(ptr %a)
  ret void
}

define void @src2() {
  %a = alloca i32
  call void @f(ptr readonly %a)
  ret void
}

define void @tgt2() {
  %a = alloca i32
  tail call void @f(ptr readonly %a)
  ret void
}

define void @src3() {
  %a = alloca i32
  call void @f(ptr writeonly %a)
  ret void
}

define void @tgt3() {
  %a = alloca i32
  tail call void @f(ptr writeonly %a)
  ret void
}

define void @src4(ptr byval(i32) %b) {
  call void @f(ptr %b)
  ret void
}

define void @tgt4(ptr byval(i32) %b) {
  tail call void @f(ptr %b)
  ret void
}

define void @src5() {
  %a = alloca i32
  store i32 1, ptr %a
  call void @f_ro_noret(ptr readonly %a)
  unreachable
}

define void @tgt5() {
  %a = alloca i32
  store i32 1, ptr %a
  tail call void @f_ro_noret(ptr readonly %a)
  unreachable
}

define void @src6(i64 %x) {
  %a = alloca i32
  %s0 = insertvalue { i64, ptr } poison, i64 %x, 0
  %s1 = insertvalue { i64, ptr } %s0, ptr %a, 1
  call void @f_agg({ i64, ptr } %s1)
  ret void
}

define void @tgt6(i64 %x) {
  %a = alloca i32
  %s0 = insertvalue { i64, ptr } poison, i64 %x, 0
  %s1 = insertvalue { i64, ptr } %s0, ptr %a, 1
  tail call void @f_agg({ i64, ptr } %s1)
  ret void
}

define ptr @src7() {
  %a = alloca i8
  store i8 7, ptr %a
  %r = call ptr @reserve(i64 16, ptr %a)
  ret ptr %r
}

define ptr @tgt7() {
  %a = alloca i8
  store i8 7, ptr %a
  %r = tail call ptr @reserve(i64 16, ptr %a)
  ret ptr %r
}

define void @src8(i1 %c) {
  %a = alloca i8
  br i1 %c, label %t, label %e
t:
  call void @f(ptr %a) memory(readwrite, argmem: none)
  ret void
e:
  call void @f(ptr %a)
  ret void
}

define void @tgt8(i1 %c) {
  %a = alloca i8
  br i1 %c, label %t, label %e
t:
  call void @f(ptr %a) memory(readwrite, argmem: none)
  ret void
e:
  tail call void @f(ptr %a)
  ret void
}

define void @src9(i1 %c) {
  %a = alloca i8
  br i1 %c, label %t, label %e
t:
  call void @f(ptr writeonly %a) memory(inaccessiblemem: read)
  ret void
e:
  call void @f(ptr writeonly %a)
  ret void
}

define void @tgt9(i1 %c) {
  %a = alloca i8
  br i1 %c, label %t, label %e
t:
  call void @f(ptr writeonly %a) memory(inaccessiblemem: read)
  ret void
e:
  tail call void @f(ptr writeonly %a)
  ret void
}

define void @src10(ptr %fp) {
  %a = alloca i32
  call void %fp(ptr %a)
  ret void
}

define void @tgt10(ptr %fp) {
  %a = alloca i32
  tail call void %fp(ptr %a)
  ret void
}

define void @src11(i1 %c) {
  %fp = select i1 %c, ptr @f_none, ptr @f
  %a = alloca i32
  call void %fp(ptr %a)
  ret void
}

define void @tgt11(i1 %c) {
  %fp = select i1 %c, ptr @f_none, ptr @f
  %a = alloca i32
  tail call void %fp(ptr %a)
  ret void
}
