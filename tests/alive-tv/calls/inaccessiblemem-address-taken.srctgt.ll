; The direct call to the address-taken @f becomes an indirect call, which
; needs its own inaccessible memory block. It used to go uncounted because
; the address-taken check looked up the function name without its '@'.
declare void @f()

define void @src(ptr %p) {
  store ptr @f, ptr %p
  call void @f()
  ret void
}

define void @tgt(ptr %p) {
  store ptr @f, ptr %p
  %q = load ptr, ptr %p
  call void %q()
  ret void
}
