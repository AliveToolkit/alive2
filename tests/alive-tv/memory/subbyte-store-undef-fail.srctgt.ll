; ERROR: Value mismatch
; undef doesn't extend to the padding

define i8 @src(ptr %p) {
  store i4 undef, ptr %p
  %v = load i8, ptr %p
  ret i8 %v
}
define i8 @tgt(ptr %p) {
  store i4 undef, ptr %p
  ret i8 200
}
