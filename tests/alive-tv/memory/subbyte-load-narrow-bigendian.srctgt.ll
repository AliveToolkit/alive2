target datalayout = "E"
; big-endian: store i16 0x0123, load i12: result is 0x123
define i12 @src(ptr %p) {
  store i16 291, ptr %p
  ret i12 291
}

define i12 @tgt(ptr %p) {
  store i16 291, ptr %p
  %v = load i12, ptr %p
  ret i12 %v
}
