; ERROR: Target is more poisonous than source

; The attributes of the 1st call can't be assumed for the 2nd call
@G = external global i8
declare void @f()

define i8 @src(i1 %c) {
  br i1 %c, label %then, label %else

then:
  call void @f() memory(read)
  ret i8 0

else:
  call void @f()
  %v = load i8, ptr @G
  ret i8 %v
}

define i8 @tgt(i1 %c) {
  br i1 %c, label %then, label %else

then:
  call void @f() memory(read)
  ret i8 0

else:
  %v = load i8, ptr @G
  call void @f()
  ret i8 %v
}
