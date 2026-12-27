; ERROR: Value mismatch

@G = global i8 0
declare void @wr(ptr) memory(argmem: write) willreturn nounwind

define i8 @src() {
  %i = ptrtoint ptr @G to i64
  %p = inttoptr i64 %i to ptr
  store i8 1, ptr @G
  call void @wr(ptr %p)
  %v = load i8, ptr @G
  ret i8 %v
}

define i8 @tgt() {
  %i = ptrtoint ptr @G to i64
  %p = inttoptr i64 %i to ptr
  store i8 1, ptr @G
  call void @wr(ptr %p)
  ret i8 1
}
