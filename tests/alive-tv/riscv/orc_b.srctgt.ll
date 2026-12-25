; orc.b sets every bit of each byte that has at least one bit set

define i32 @src(i32 %x) {
  %r = call i32 @llvm.riscv.orc.b.i32(i32 %x)
  ret i32 %r
}

define i32 @tgt(i32 %x) {
  %v = bitcast i32 %x to <4 x i8>
  %nz = icmp ne <4 x i8> %v, zeroinitializer
  %ext = sext <4 x i1> %nz to <4 x i8>
  %r = bitcast <4 x i8> %ext to i32
  ret i32 %r
}

define i64 @src1() {
  %r = call i64 @llvm.riscv.orc.b.i64(i64 72057594037928064)
  ret i64 %r
}

define i64 @tgt1() {
  ret i64 -72057594037927681
}

define i64 @src2(i64 %x) {
  %r = call i64 @llvm.riscv.orc.b.i64(i64 poison)
  ret i64 %r
}

define i64 @tgt2(i64 %x) {
  ret i64 %x
}

declare i32 @llvm.riscv.orc.b.i32(i32)
declare i64 @llvm.riscv.orc.b.i64(i64)
