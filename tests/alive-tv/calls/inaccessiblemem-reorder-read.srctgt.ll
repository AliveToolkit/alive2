declare i32 @get() memory(read, inaccessiblemem: none) willreturn nounwind nosync
declare void @llvm.sideeffect()

define i32 @src() {
  %x = call i32 @get()
  call void @llvm.sideeffect()
  ret i32 %x
}

define i32 @tgt() {
  call void @llvm.sideeffect()
  %x = call i32 @get()
  ret i32 %x
}
