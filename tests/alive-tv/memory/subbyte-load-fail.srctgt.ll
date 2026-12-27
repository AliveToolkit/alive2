; ERROR: Target is more poisonous than source
; the load is poison if the padding is not zero

define i4 @src(ptr %p) {
  %w = load i8, ptr %p
  %v = trunc i8 %w to i4
  ret i4 %v
}
define i4 @tgt(ptr %p) {
  %v = load i4, ptr %p
  ret i4 %v
}
