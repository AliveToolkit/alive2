declare float @identity(float returned)

define i32 @main() {
  %x = call nnan float @identity(float 0x7FF8000000000000)
  ret i32 0
}

; CHECK: %x = poison
; CHECK: Returned #x00000000 / non-poison=true
; CHECK-NOT: UB triggered
