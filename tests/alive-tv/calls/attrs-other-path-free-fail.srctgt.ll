; ERROR: Source is more defined than target

declare void @f()

define void @src(ptr %p, i1 %c) {
  %v = load i8, ptr %p
  br i1 %c, label %then, label %else

then:
  call void @f() memory(read)
  ret void

else:
  call void @f()
  ret void
}

define void @tgt(ptr %p, i1 %c) {
  %v = load i8, ptr %p
  br i1 %c, label %then, label %else

then:
  call void @f() memory(read)
  ret void

else:
  call void @f()
  %v2 = load i8, ptr %p
  ret void
}
