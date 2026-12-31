; violating nnan yields poison; it's not UB

declare float @f(float)

define i32 @src(float %x) {
  %r = call float @f(float %x)
  ret i32 0
}

define i32 @tgt(float %x) {
  %r = call nnan float @f(float %x)
  ret i32 0
}
