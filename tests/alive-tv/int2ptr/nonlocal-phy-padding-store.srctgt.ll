@g = external global ptr

define ptr @src(i64 %x) {
  %dummy = inttoptr i64 %x to ptr
  %p = load ptr, ptr @g
  %r = getelementptr i8, ptr %p, i64 0
  store ptr %r, ptr @g
  ret ptr %dummy
}

define ptr @tgt(i64 %x) {
  %dummy = inttoptr i64 %x to ptr
  ret ptr %dummy
}
