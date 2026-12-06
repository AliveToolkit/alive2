define noundef i32 @main() {
  %a = add i32 1, 2
  ret i32 %a
}

; CHECK: Returned #x00000003 / non-poison=true
; CHECK-NOT: UB triggered
