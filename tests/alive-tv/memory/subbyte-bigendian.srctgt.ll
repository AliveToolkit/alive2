; TEST-ARGS: -bidirectional
target datalayout = "E"

define i12 @src1(ptr %p) {
  store i16 291, ptr %p
  %v = load i12, ptr %p
  ret i12 %v
}
define i12 @tgt1(ptr %p) {
  store i16 291, ptr %p
  ret i12 291
}

; 0xf123: the padding is in the byte at the lowest address, with lane 0
define <3 x i4> @src2(ptr %p) {
  store i16 61731, ptr %p
  %v = load <3 x i4>, ptr %p
  ret <3 x i4> %v
}
define <3 x i4> @tgt2(ptr %p) {
  store i16 61731, ptr %p
  ret <3 x i4> <i4 poison, i4 2, i4 3>
}
