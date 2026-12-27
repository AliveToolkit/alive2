; ERROR: Mismatch in memory
; One of the bytes is 1. Which one depends on undef.

define void @src(ptr %p) {
  %u = zext i2 undef to i32
  %u8 = shl i32 %u, 3
  %x = shl i32 1, %u8
  store i32 %x, ptr %p, align 1
  ret void
}

define void @tgt(ptr %p) {
  store i32 0, ptr %p, align 1
  ret void
}
