; ERROR: Mismatch in memory
; the last byte is only partially poison, so the padding must be zero

define void @src(ptr %p) {
  store <3 x i2> <i2 1, i2 1, i2 poison>, ptr %p
  ret void
}
define void @tgt(ptr %p) {
  store i8 -59, ptr %p
  ret void
}
