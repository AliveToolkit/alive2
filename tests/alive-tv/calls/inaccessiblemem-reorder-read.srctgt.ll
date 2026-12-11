; Moving a call that can't access inaccessible memory past llvm.sideeffect
; (which only accesses inaccessible memory) is fine. This used to fail
; because the bid of the first nonlocal block returned by loads/calls was
; off by one, which made fn call refinement compare the inaccessible memory
; block of llvm.sideeffect.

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
