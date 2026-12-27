; A partially poison last byte: every data bit is poison -> padding is poison,
; so tgt may write anything to the whole last byte
define void @src1(ptr %p) {
  store <3 x i4> <i4 1, i4 3, i4 poison>, ptr %p
  ret void
}
define void @tgt1(ptr %p) {
  store <4 x i4> <i4 1, i4 3, i4 0, i4 7>, ptr %p
  ret void
}

; Only some data bits of the last byte are poison -> padding is zero
define void @src2(ptr %p) {
  store <3 x i2> <i2 1, i2 1, i2 poison>, ptr %p
  ret void
}
define void @tgt2(ptr %p) {
  store i8 53, ptr %p
  ret void
}

; The value may be undef, but the padding is still zero
define i8 @src3(ptr %p) {
  store i4 undef, ptr %p
  %v = load i8, ptr %p
  ret i8 %v
}
define i8 @tgt3(ptr %p) {
  store i4 undef, ptr %p
  ret i8 11
}

define i1 @src4(ptr %p) {
  call void @llvm.memset.p0.i64(ptr %p, i8 -1, i64 4, i1 0)
  %v = load i1, ptr %p
  ret i1 %v
}
define i1 @tgt4(ptr %p) {
  call void @llvm.memset.p0.i64(ptr %p, i8 -1, i64 4, i1 0)
  ret i1 poison
}

define {i1, i8} @src5(ptr %p, {i1, i8} %x) {
  store {i1, i8} %x, ptr %p
  %v = load {i1, i8}, ptr %p
  ret {i1, i8} %v
}
define {i1, i8} @tgt5(ptr %p, {i1, i8} %x) {
  %a = extractvalue {i1, i8} %x, 0
  %b = extractvalue {i1, i8} %x, 1
  %z = zext i1 %a to i8
  store i8 %z, ptr %p
  %q = getelementptr i8, ptr %p, i64 1
  store i8 %b, ptr %q
  ret {i1, i8} %x
}

@g = constant <3 x i4> <i4 1, i4 2, i4 3>
define i16 @src6() {
  %v = load i16, ptr @g
  ret i16 %v
}
define i16 @tgt6() {
  ret i16 801
}

declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)
