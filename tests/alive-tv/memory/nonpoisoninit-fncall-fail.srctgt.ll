; TEST-ARGS: -disable-poison-input
; ERROR: Target is more poisonous than source

@g = external global i8
declare void @f() willreturn

define i8 @src() {
  call void @f()
  %v = load i8, ptr @g
  %fr = freeze i8 %v
  ret i8 %fr
}

define i8 @tgt() {
  call void @f()
  %v = load i8, ptr @g
  ret i8 %v
}
