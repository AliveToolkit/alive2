; ERROR: Value mismatch
; the fadd & fsub do not have the flag, so the expression cannot be rewritten

define half @src(i1 noundef %c, half noundef %x) {
  %a = fadd half %x, 1.0
  %s = select reassoc i1 %c, half %a, half %x
  %r = fsub half %s, %x
  ret half %r
}

define half @tgt(i1 noundef %c, half noundef %x) {
  %r = select reassoc i1 %c, half 1.0, half 0.0
  ret half %r
}
