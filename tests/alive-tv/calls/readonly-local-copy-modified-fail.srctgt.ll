; ERROR: Source is more defined than target
declare i32 @f(ptr captures(none)) memory(argmem: read)

define i32 @src(ptr align 4 %val) {
  %copy = alloca [16 x i8], align 4
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %copy, ptr align 4 %val, i64 16, i1 false)
  store i8 0, ptr %val
  %r = call i32 @f(ptr %copy)
  ret i32 %r
}

define i32 @tgt(ptr align 4 %val) {
  store i8 0, ptr %val
  %r = call i32 @f(ptr %val)
  ret i32 %r
}
