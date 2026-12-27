; TEST-ARGS: -tgt-is-asm

@g1 = constant i1 true
@g2 = constant <3 x i4> <i4 1, i4 2, i4 3>

define i8 @src1() {
  %v = load i1, ptr @g1
  %z = zext i1 %v to i8
  ret i8 %z
}
define i8 @tgt1() {
  %v = load i8, ptr @g1
  ret i8 %v
}

define i16 @src2() {
  %v = load <3 x i4>, ptr @g2
  %b = bitcast <3 x i4> %v to i12
  %z = zext i12 %b to i16
  ret i16 %z
}
define i16 @tgt2() {
  %v = load i16, ptr @g2
  ret i16 %v
}
