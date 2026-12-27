; orc.b works byte by byte: a non-zero word does not become all ones

define i32 @src(i32 %x) {
  %r = call i32 @llvm.riscv.orc.b.i32(i32 %x)
  ret i32 %r
}

define i32 @tgt(i32 %x) {
  %nz = icmp ne i32 %x, 0
  %r = sext i1 %nz to i32
  ret i32 %r
}

declare i32 @llvm.riscv.orc.b.i32(i32)

; ERROR: Value mismatch
