; SKIP-IDENTITY
; ERROR: Unsupported pointer size
target datalayout = "p:128:128-i128:128"

define ptr @src(ptr %p) {
  ret ptr %p
}

define ptr @tgt(ptr %p) {
  ret ptr %p
}
