; The poison argument in src may be @g, so the two calls can read different
; values. This used to verify because the blocks that tgt's call may read
; were computed from src's pointer arguments.
; ERROR: Source is more defined than target

@g = global i8 0

declare i8 @f(ptr) memory(argmem: read) willreturn nounwind

define i8 @src() {
  store i8 1, ptr @g
  %r = call i8 @f(ptr poison)
  ret i8 %r
}

define i8 @tgt() {
  store i8 2, ptr @g
  %r = call i8 @f(ptr @g)
  store i8 1, ptr @g
  ret i8 %r
}
