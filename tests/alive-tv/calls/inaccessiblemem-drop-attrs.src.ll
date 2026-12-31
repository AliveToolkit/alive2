; tgt drops memory attributes; the functions still can't access inaccessible memory

declare void @ia() memory(inaccessiblemem: readwrite) nounwind willreturn
declare i8 @g() nounwind willreturn
declare void @w() nounwind willreturn
declare void @f() memory(readwrite, inaccessiblemem: none) nounwind willreturn

define i8 @read() {
  %x = call i8 @g() memory(read, inaccessiblemem: none)
  call void @ia()
  ret i8 %x
}

define void @write() {
  call void @ia()
  call void @w() memory(write)
  ret void
}

define void @indirect(ptr %p, ptr %q) {
  %c = icmp eq ptr %p, @f
  %s = select i1 %c, ptr %p, ptr %q
  call void %s() nounwind willreturn
  ret void
}

define void @devirt(ptr %p) {
  %c = icmp eq ptr %p, @f
  call void @llvm.assume(i1 %c)
  call void %p() nounwind willreturn
  ret void
}
