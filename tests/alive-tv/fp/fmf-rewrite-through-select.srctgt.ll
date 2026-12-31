; ERROR: Couldn't prove the correctness of the transformation
; the whole expression has the flag, so it can be rewritten

define half @src(i1 %c, half noundef %x) {
  %a = fadd reassoc half %x, 1.0
  %s = select reassoc i1 %c, half %a, half %x
  %r = fadd reassoc half %s, 2048.0
  ret half %r
}
define half @tgt(i1 %c, half noundef %x) {
  %k = select reassoc i1 %c, half 2049.0, half 2048.0
  %r = fadd reassoc half %x, %k
  ret half %r
}
