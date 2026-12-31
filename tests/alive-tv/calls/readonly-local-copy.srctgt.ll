declare i32 @cmp(ptr captures(none), ptr captures(none)) memory(argmem: read)

define i32 @src(ptr align 4 %val, ptr %other) {
  %copy = alloca [16 x i8], align 4
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %copy, ptr align 4 %val, i64 16, i1 false)
  %r = call i32 @cmp(ptr %copy, ptr %other)
  ret i32 %r
}

define i32 @tgt(ptr align 4 %val, ptr %other) {
  %r = call i32 @cmp(ptr %val, ptr %other)
  ret i32 %r
}
