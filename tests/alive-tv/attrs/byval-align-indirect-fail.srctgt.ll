; ERROR: Source is more defined than target
; indirect call: the alignment of the copy can't change

define void @src(ptr %f) {
  %a = alloca i32, align 16
  store i32 0, ptr %a
  call void %f(ptr byval(i32) align 8 %a)
  ret void
}

define void @tgt(ptr %f) {
  %a = alloca i32, align 16
  store i32 0, ptr %a
  call void %f(ptr byval(i32) align 4 %a)
  ret void
}
