; accesses through a pointer to @H can't touch @G

@G = global i8 0
@H = global i8 0
declare i8 @rd(ptr) memory(argmem: read) willreturn nounwind
declare void @wr(ptr) memory(argmem: write) willreturn nounwind

define i8 @src() {
  %i = ptrtoint ptr @H to i64
  %p = inttoptr i64 %i to ptr
  store i8 1, ptr @G
  call void @wr(ptr %p)
  %v = load i8, ptr @G
  ret i8 %v
}

define i8 @tgt() {
  %i = ptrtoint ptr @H to i64
  %p = inttoptr i64 %i to ptr
  store i8 1, ptr @G
  call void @wr(ptr %p)
  ret i8 1
}

define i8 @src1() {
  %i = ptrtoint ptr @H to i64
  %p = inttoptr i64 %i to ptr
  store i8 1, ptr @G
  %r = call i8 @rd(ptr %p)
  store i8 0, ptr @G
  ret i8 %r
}

define i8 @tgt1() {
  %i = ptrtoint ptr @H to i64
  %p = inttoptr i64 %i to ptr
  %r = call i8 @rd(ptr %p)
  store i8 0, ptr @G
  ret i8 %r
}
