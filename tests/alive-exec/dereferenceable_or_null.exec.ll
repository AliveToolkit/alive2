define ptr @main() {
  %pp = alloca ptr
  store ptr null, ptr %pp
  %p = load ptr, ptr %pp, !dereferenceable_or_null !{i64 1}
  ret ptr %p
}

; CHECK: Returned
; CHECK: non-poison=true
; CHECK-NOT: UB triggered
