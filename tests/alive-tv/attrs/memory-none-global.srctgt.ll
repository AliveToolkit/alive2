; Counterpart to memory-none-constglobal, with the same 1-bit bid layout:
; reading a mutable global must still be flagged under memory(none).
; ERROR: Source is more defined than target

@c = external constant i32
@g = external global i32

define i32 @src() {
  %x = load i32, ptr @c
  %y = load i32, ptr @g
  %r = add i32 %x, %y
  ret i32 %r
}

define i32 @tgt() memory(none) {
  %x = load i32, ptr @c
  %y = load i32, ptr @g
  %r = add i32 %x, %y
  ret i32 %r
}
