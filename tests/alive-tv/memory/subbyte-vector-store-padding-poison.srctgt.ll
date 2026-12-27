; lane 2 poison -> every data bit of the last byte is poison -> padding
; is poison, so tgt may write anything to the whole last byte
define void @src(ptr %p) {
  store <3 x i4> <i4 1, i4 3, i4 poison>, ptr %p
  ret void
}

define void @tgt(ptr %p) {
  store <4 x i4> <i4 1, i4 3, i4 0, i4 7>, ptr %p
  ret void
}
