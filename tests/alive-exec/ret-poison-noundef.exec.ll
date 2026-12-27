define noundef i32 @main() {
  ret i32 poison
}

; CHECK: return = UB triggered!
; CHECK-NOT: Returned
