; ERROR: Source is more defined than target
; One of the first 4 bytes is 1. Which one depends on undef.

declare void @g(ptr byval([12 x i8]))

define void @src() {
  %a = alloca [12 x i8], align 1
  call void @llvm.memset.p0.i64(ptr %a, i8 0, i64 12, i1 false)
  %u = zext i2 undef to i32
  %u8 = shl i32 %u, 3
  %x = shl i32 1, %u8
  store i32 %x, ptr %a, align 1
  call void @g(ptr byval([12 x i8]) %a)
  ret void
}

define void @tgt() {
  %a = alloca [12 x i8], align 1
  call void @llvm.memset.p0.i64(ptr %a, i8 0, i64 12, i1 false)
  call void @g(ptr byval([12 x i8]) %a)
  ret void
}

declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)
