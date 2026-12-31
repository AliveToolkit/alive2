declare void @f(i32, ptr readnone)
declare void @f_vararg(ptr readnone, ...)

define void @src(ptr %fp) {
  %a = alloca i32
  %c = icmp eq ptr %fp, @f
  br i1 %c, label %then, label %else

then:
  call void %fp(i32 0, ptr %a)
  ret void

else:
  ret void
}

define void @tgt(ptr %fp) {
  %a = alloca i32
  %c = icmp eq ptr %fp, @f
  br i1 %c, label %then, label %else

then:
  tail call void %fp(i32 0, ptr %a)
  ret void

else:
  ret void
}

define void @src2(ptr %fp) {
  %a = alloca i32
  %c = icmp eq ptr %fp, @f_vararg
  br i1 %c, label %then, label %else

then:
  call void (ptr, ...) %fp(ptr %a, i32 0)
  ret void

else:
  ret void
}

define void @tgt2(ptr %fp) {
  %a = alloca i32
  %c = icmp eq ptr %fp, @f_vararg
  br i1 %c, label %then, label %else

then:
  tail call void (ptr, ...) %fp(ptr %a, i32 0)
  ret void

else:
  ret void
}
