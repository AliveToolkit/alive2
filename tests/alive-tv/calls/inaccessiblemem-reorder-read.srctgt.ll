declare i32 @get() memory(read, inaccessiblemem: none) willreturn nounwind nosync
declare void @w()
declare ptr @g() memory(read) willreturn nounwind
declare ptr @h() memory(read) willreturn nounwind
declare void @llvm.sideeffect()

define i32 @src() {
  %x = call i32 @get()
  call void @llvm.sideeffect()
  ret i32 %x
}

define i32 @tgt() {
  call void @llvm.sideeffect()
  %x = call i32 @get()
  ret i32 %x
}

; int2ptr in tgt only
define i64 @src1(i64 %a) {
  %x = call i32 @get()
  call void @llvm.sideeffect()
  %z = zext i32 %x to i64
  %r = add i64 %z, %a
  ret i64 %r
}

define i64 @tgt1(i64 %a) {
  %p = inttoptr i64 %a to ptr
  %q = ptrtoint ptr %p to i64
  call void @llvm.sideeffect()
  %x = call i32 @get()
  %z = zext i32 %x to i64
  %r = add i64 %z, %q
  ret i64 %r
}

; repeated loads of the same pointer count as a single nonlocal block
define i32 @src2(ptr %a) {
  %p1 = load ptr, ptr %a
  call void @w()
  %p2 = load ptr, ptr %a
  call void @w()
  %p3 = load ptr, ptr %a
  %q1 = call ptr @g()
  %q2 = call ptr @h()
  store i8 0, ptr %p1
  store i8 0, ptr %p2
  store i8 0, ptr %p3
  store i8 0, ptr %q1
  store i8 0, ptr %q2
  %x = call i32 @get()
  call void @llvm.sideeffect()
  ret i32 %x
}

define i32 @tgt2(ptr %a) {
  %p1 = load ptr, ptr %a
  call void @w()
  %p2 = load ptr, ptr %a
  call void @w()
  %p3 = load ptr, ptr %a
  %q1 = call ptr @g()
  %q2 = call ptr @h()
  store i8 0, ptr %p1
  store i8 0, ptr %p2
  store i8 0, ptr %p3
  store i8 0, ptr %q1
  store i8 0, ptr %q2
  call void @llvm.sideeffect()
  %x = call i32 @get()
  ret i32 %x
}
