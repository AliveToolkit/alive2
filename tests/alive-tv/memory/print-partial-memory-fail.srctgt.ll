; The model doesn't assign a value to the contents of the blocks. Check that we
; can still print the counterexample.

define i8 @src(ptr %p) {
  %a = load i8, ptr %p
  %z = freeze i8 %a
  ret i8 %z
}
define i8 @tgt(ptr %p) {
  %q = getelementptr i8, ptr %p, i64 8
  %b = load i8, ptr %q
  %a = load i8, ptr %p
  %z = freeze i8 %a
  %w = freeze i8 %b
  %n = and i8 %w, 0
  %r = or i8 %z, %n
  ret i8 %r
}

; ERROR: Source is more defined than target
