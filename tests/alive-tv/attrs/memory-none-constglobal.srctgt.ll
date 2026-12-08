; Reading constant globals is allowed under memory(none). With two constant
; globals and no other blocks, the bid is 1 bit wide and the empty
; writable-global range used to wrap around and cover every global.

@a = external constant i32
@b = external constant i32

define i32 @src() {
  %x = load i32, ptr @a
  %y = load i32, ptr @b
  %r = add i32 %x, %y
  ret i32 %r
}

define i32 @tgt() memory(none) {
  %x = load i32, ptr @a
  %y = load i32, ptr @b
  %r = add i32 %x, %y
  ret i32 %r
}
