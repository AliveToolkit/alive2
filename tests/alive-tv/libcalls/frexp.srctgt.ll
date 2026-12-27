declare double @frexp(double, ptr)
declare float @frexpf(float, ptr)
declare fp128 @frexpl(fp128, ptr)

define double @src(double %x, ptr %p) {
  %r = call double @frexp(double %x, ptr %p)
  ret double %r
}

define double @tgt(double %x, ptr %p) {
  %r = call double @frexp(double %x, ptr %p) willreturn memory(argmem: write)
  ret double %r
}

define float @src2(float %x, ptr %p) {
  %r = call float @frexpf(float %x, ptr %p)
  ret float %r
}

define float @tgt2(float %x, ptr %p) {
  %r = call float @frexpf(float %x, ptr %p) willreturn memory(argmem: write)
  ret float %r
}

define fp128 @src3(fp128 %x, ptr %p) {
  %r = call fp128 @frexpl(fp128 %x, ptr %p)
  ret fp128 %r
}

define fp128 @tgt3(fp128 %x, ptr %p) {
  %r = call fp128 @frexpl(fp128 %x, ptr %p) willreturn memory(argmem: write)
  ret fp128 %r
}
