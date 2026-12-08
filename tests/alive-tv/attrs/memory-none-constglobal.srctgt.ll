; Reading constant globals is allowed under memory(none)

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
