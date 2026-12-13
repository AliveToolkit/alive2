; TEST-ARGS: -bidirectional
; 0xf123: padding of the last byte is nonzero, so lane 2 (the only lane in
; that byte) is poison; lanes 0 and 1 are defined
define <3 x i4> @src(ptr %p) {
  store i16 61731, ptr %p
  ret <3 x i4> <i4 3, i4 2, i4 poison>
}

define <3 x i4> @tgt(ptr %p) {
  store i16 61731, ptr %p
  %v = load <3 x i4>, ptr %p
  ret <3 x i4> %v
}
