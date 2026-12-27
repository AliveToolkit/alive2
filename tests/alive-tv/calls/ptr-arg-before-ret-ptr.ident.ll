; the constraints on @f's arguments can't depend on the number of nonlocal
; blocks seen before the call

declare void @f(ptr)
declare ptr @g()

define ptr @readonly() {
  %a = alloca i8
  call void @f(ptr readonly %a)
  %p = call ptr @g()
  ret ptr %p
}

define ptr @poison() {
  %a = getelementptr i8, ptr poison, i64 1
  call void @f(ptr %a)
  %p = call ptr @g()
  ret ptr %p
}
