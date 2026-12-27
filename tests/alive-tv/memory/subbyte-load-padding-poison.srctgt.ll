; load i12 is poison if any padding bit is nonzero or poison (or any value
; bit is poison); otherwise it is the truncation of the i16 at the same address
define i12 @src(ptr %p) {
  %v = load i12, ptr %p
  ret i12 %v
}

define i12 @tgt(ptr %p) {
  %w = load i16, ptr %p
  %hi = lshr i16 %w, 12
  %ok = icmp eq i16 %hi, 0
  %t = trunc i16 %w to i12
  %r = select i1 %ok, i12 %t, i12 poison
  ret i12 %r
}
