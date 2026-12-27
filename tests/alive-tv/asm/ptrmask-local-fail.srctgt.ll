; TEST-ARGS: -tgt-is-asm

define i8 @src(i8 %x) {
  ret i8 0
}

define i8 @tgt(i8 %x) {
  %s = alloca [64 x i8], align 16
  %p = getelementptr i8, ptr %s, i64 32
  %m = call ptr @llvm.ptrmask.p0.i64(ptr %p, i64 -32)
  store i8 %x, ptr %m
  %r = load i8, ptr %m
  ret i8 %r
}

declare ptr @llvm.ptrmask.p0.i64(ptr, i64)

; ERROR: Value mismatch
