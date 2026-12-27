; ERROR: Source is more defined than target

@G = global i8 0
declare i8 @rd(ptr) memory(argmem: read) willreturn nounwind

define i8 @src() {
  %i = ptrtoint ptr @G to i64
  %p = inttoptr i64 %i to ptr
  store i8 1, ptr @G
  %r = call i8 @rd(ptr %p)
  store i8 0, ptr @G
  ret i8 %r
}

define i8 @tgt() {
  %i = ptrtoint ptr @G to i64
  %p = inttoptr i64 %i to ptr
  %r = call i8 @rd(ptr %p)
  store i8 0, ptr @G
  ret i8 %r
}
