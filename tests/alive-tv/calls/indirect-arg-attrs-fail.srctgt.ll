; ERROR: Value mismatch

declare void @f(ptr readonly, ptr) memory(argmem: readwrite)

define i8 @src(ptr %a, ptr %b, ptr %fp) {
  store i8 1, ptr %b
  %cmp = icmp eq ptr %fp, @f
  br i1 %cmp, label %then, label %else
then:
  call void %fp(ptr %a, ptr %b)
  %v = load i8, ptr %b
  ret i8 %v
else:
  ret i8 0
}

define i8 @tgt(ptr %a, ptr %b, ptr %fp) {
  store i8 1, ptr %b
  %cmp = icmp eq ptr %fp, @f
  br i1 %cmp, label %then, label %else
then:
  call void %fp(ptr %a, ptr %b)
  ret i8 1
else:
  ret i8 0
}
