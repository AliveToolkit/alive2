declare i32 @g1(ptr byval(i32)) memory(argmem: read) willreturn
declare void @g2(ptr byval(i32))
declare void @g3(ptr byval(i32) align 8)
declare void @g4(ptr)

; no explicit align: uses the alignment of the type, so src is UB
define i32 @src() {
  %a = alloca i64, align 8
  store i64 0, ptr %a, align 8
  %p = getelementptr i8, ptr %a, i64 1
  %r = call i32 @g1(ptr byval(i32) %p)
  ret i32 %r
}

define i32 @tgt() {
  %a = alloca i64, align 8
  store i64 -1, ptr %a, align 8
  %p = getelementptr i8, ptr %a, i64 1
  %r = call i32 @g1(ptr byval(i32) %p)
  ret i32 %r
}

; no explicit align: uses the alignment of the type
define i64 @src1(ptr byval(i32) %p) {
  %i = ptrtoint ptr %p to i64
  %r = and i64 %i, 3
  ret i64 %r
}

define i64 @tgt1(ptr byval(i32) %p) {
  ret i64 0
}

; explicit align that is the same as the type's
define void @src2(ptr %p) {
  call void @g2(ptr byval(i32) %p)
  ret void
}
define void @tgt2(ptr %p) {
  call void @g2(ptr byval(i32) align 4 %p)
  ret void
}

; align in the declaration only vs also in the call
define void @src3(ptr %p) {
  call void @g3(ptr byval(i32) %p)
  ret void
}
define void @tgt3(ptr %p) {
  call void @g3(ptr byval(i32) align 8 %p)
  ret void
}

; the alignment can change if not byval
define void @src4(ptr align 8 %p) {
  call void @g4(ptr align 4 %p)
  ret void
}
define void @tgt4(ptr align 8 %p) {
  call void @g4(ptr align 8 %p)
  ret void
}

; specialize indirect call
define void @src5(ptr %f, ptr %p) {
  %c = icmp eq ptr %f, @g3
  store i32 0, ptr %p
  call void %f(ptr byval(i32) align 8 %p)
  ret void
}
define void @tgt5(ptr %f, ptr %p) {
  store i32 0, ptr %p
  %c = icmp eq ptr %f, @g3
  br i1 %c, label %direct, label %indirect
direct:
  call void @g3(ptr byval(i32) align 8 %p)
  ret void
indirect:
  call void %f(ptr byval(i32) align 8 %p)
  ret void
}
