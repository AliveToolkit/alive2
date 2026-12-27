; TEST-ARGS: -bidirectional

; load iN == byte-sized load + trunc nuw
define i12 @src1(ptr %p) {
  %v = load i12, ptr %p
  ret i12 %v
}
define i12 @tgt1(ptr %p) {
  %w = load i16, ptr %p
  %v = trunc nuw i16 %w to i12
  ret i12 %v
}

; memory bytes wider than 8 bits
define i25 @src2(ptr %p) {
  %v = load i25, ptr %p
  ret i25 %v
}
define i25 @tgt2(ptr %p) {
  %w = load i32, ptr %p
  %v = trunc nuw i32 %w to i25
  ret i25 %v
}

; wide memory bytes with one poison bit per i8
define i25 @src3(<4 x i8> %x) {
  %q = alloca i32
  store <4 x i8> %x, ptr %q
  %v = load i25, ptr %q
  ret i25 %v
}
define i25 @tgt3(<4 x i8> %x) {
  %w = bitcast <4 x i8> %x to i32
  %v = trunc nuw i32 %w to i25
  ret i25 %v
}

; pointer bytes
define i63 @src4(ptr %p, ptr %q) {
  store ptr %q, ptr %p
  %v = load i63, ptr %p
  ret i63 %v
}
define i63 @tgt4(ptr %p, ptr %q) {
  store ptr %q, ptr %p
  %w = load i64, ptr %p
  %v = trunc nuw i64 %w to i63
  ret i63 %v
}

; store iN == zext + byte-sized store
define void @src5(ptr %p, i1 %x) {
  store i1 %x, ptr %p
  ret void
}
define void @tgt5(ptr %p, i1 %x) {
  %z = zext i1 %x to i8
  store i8 %z, ptr %p
  ret void
}

; wide memory bytes with one poison bit per data bit
define <8 x i4> @src6(i25 %x) {
  %q = alloca i32
  store i25 %x, ptr %q
  %v = load <8 x i4>, ptr %q
  ret <8 x i4> %v
}
define <8 x i4> @tgt6(i25 %x) {
  %z = zext i25 %x to i32
  %v = bitcast i32 %z to <8 x i4>
  ret <8 x i4> %v
}

; 0xf123: padding of the last byte is nonzero, so lane 2 (the only lane in
; that byte) is poison; lanes 0 and 1 are defined
define <3 x i4> @src7(ptr %p) {
  store i16 61731, ptr %p
  %v = load <3 x i4>, ptr %p
  ret <3 x i4> %v
}
define <3 x i4> @tgt7(ptr %p) {
  store i16 61731, ptr %p
  ret <3 x i4> <i4 3, i4 2, i4 poison>
}

; 0x8021: lanes 1 (straddles both bytes) and 2 have bits in the last byte
define <3 x i5> @src8(ptr %p) {
  store i16 32801, ptr %p
  %v = load <3 x i5>, ptr %p
  ret <3 x i5> %v
}
define <3 x i5> @tgt8(ptr %p) {
  store i16 32801, ptr %p
  ret <3 x i5> <i5 1, i5 poison, i5 poison>
}
