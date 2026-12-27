@g = external global ptr
declare void @f() willreturn

define i8 @src() {
  store i64 1, ptr @g
  call void @f()
  %p = load ptr, ptr @g
  %v = load i8, ptr %p
  ret i8 %v
}

define i8 @tgt() {
  store i64 1, ptr @g
  call void @f()
  unreachable
}

; ERROR: Source is more defined than target
