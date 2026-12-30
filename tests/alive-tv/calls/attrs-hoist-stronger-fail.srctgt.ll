; ERROR: Source is more defined than target

declare void @f()

define void @src(i1 %c) {
  br i1 %c, label %then, label %else

then:
  call void @f() memory(read)
  ret void

else:
  call void @f()
  ret void
}

define void @tgt(i1 %c) {
  call void @f() memory(read)
  ret void
}
