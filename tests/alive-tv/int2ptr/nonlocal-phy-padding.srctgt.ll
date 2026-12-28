@g = external global ptr

define ptr @src(i1 noundef %c, i64 %x) {
  %dummy = inttoptr i64 %x to ptr
  %p = load ptr, ptr @g
  %r = getelementptr i8, ptr %p, i64 0
  %res = select i1 %c, ptr %r, ptr %dummy
  ret ptr %res
}

define ptr @tgt(i1 noundef %c, i64 %x) {
  %dummy = inttoptr i64 %x to ptr
  %p = load ptr, ptr @g
  %res = select i1 %c, ptr %p, ptr %dummy
  ret ptr %res
}
