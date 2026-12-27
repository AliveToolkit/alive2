; ERROR: Source is more defined than target
; the alignment of the copy can't increase: it's part of the ABI

declare void @g(ptr byval(i32) align 1)

define void @src() {
  %a = alloca i32, align 16
  store i32 0, ptr %a
  call void @g(ptr byval(i32) align 4 %a)
  ret void
}

define void @tgt() {
  %a = alloca i32, align 16
  store i32 0, ptr %a
  call void @g(ptr byval(i32) align 8 %a)
  ret void
}
