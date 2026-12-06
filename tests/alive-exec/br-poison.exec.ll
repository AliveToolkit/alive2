define i32 @main() {
  br i1 poison, label %a, label %b
a:
  ret i32 1
b:
  ret i32 2
}

; CHECK: br = UB triggered!
; CHECK-NOT: Returned
