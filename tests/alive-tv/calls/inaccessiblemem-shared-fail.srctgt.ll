; ERROR: Source is more defined than target
; https://github.com/AliveToolkit/alive2/issues/1484

declare void @set() memory(inaccessiblemem: write) nounwind willreturn
declare i8 @get() memory(inaccessiblemem: read) nounwind willreturn

define i8 @src() {
  call void @set()
  %x = call i8 @get()
  ret i8 %x
}

define i8 @tgt() {
  %x = call i8 @get()
  call void @set()
  ret i8 %x
}
