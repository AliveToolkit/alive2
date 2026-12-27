target triple = "x86_64-apple-macosx10.15.0"

declare void @memset_pattern4(ptr, ptr, i64)

define void @main(ptr %dst) {
  %pat = alloca i32
  store i32 42, ptr %pat
  tail call void @memset_pattern4(ptr %dst, ptr %pat, i64 4)
  ret void
}

; CHECK: memset_pattern4 = UB triggered!
; CHECK-NOT: Returned
