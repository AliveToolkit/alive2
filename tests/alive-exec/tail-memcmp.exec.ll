declare i32 @memcmp(ptr, ptr, i64)

define i32 @main() {
  %r = tail call i32 @memcmp(ptr poison, ptr poison, i64 0)
  ret i32 %r
}

; CHECK: Returned #x00000000 / non-poison=true
; CHECK-NOT: UB triggered
