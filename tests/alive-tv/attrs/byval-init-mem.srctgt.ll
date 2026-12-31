@g = external global ptr

define i8 @src(ptr byval(i8) %p) {
  %q = load ptr, ptr @g
  store i8 1, ptr %p
  store i8 2, ptr %q
  %v = load i8, ptr %p
  ret i8 %v
}

define i8 @tgt(ptr byval(i8) %p) {
  %q = load ptr, ptr @g
  store i8 1, ptr %p
  store i8 2, ptr %q
  ret i8 1
}

define i8 @src_self(ptr byval(ptr) %p) {
  %q = load ptr, ptr %p
  store i8 1, ptr %p
  store i8 2, ptr %q
  %v = load i8, ptr %p
  ret i8 %v
}

define i8 @tgt_self(ptr byval(ptr) %p) {
  %q = load ptr, ptr %p
  store i8 1, ptr %p
  store i8 2, ptr %q
  ret i8 1
}
