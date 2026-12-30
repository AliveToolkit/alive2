; ERROR: Source is more defined than target

declare void @f(ptr, ...)

define void @src(ptr %fp, ptr %p) {
  %a = alloca i32
  %c = icmp eq ptr %fp, @f
  br i1 %c, label %then, label %else

then:
  call void (ptr, ...) %fp(ptr %p, ptr %a)
  ret void

else:
  ret void
}

define void @tgt(ptr %fp, ptr %p) {
  %a = alloca i32
  %c = icmp eq ptr %fp, @f
  br i1 %c, label %then, label %else

then:
  tail call void (ptr, ...) %fp(ptr %p, ptr %a)
  ret void

else:
  ret void
}
