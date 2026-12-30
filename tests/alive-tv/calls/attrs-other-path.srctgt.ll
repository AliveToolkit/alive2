declare void @f()
declare noundef i8 @g() willreturn nounwind

define i8 @src(i1 %c) {
  br i1 %c, label %then, label %else

then:
  call void @f() memory(read)
  ret i8 0

else:
  call void @f()
  ret i8 1
}

define i8 @tgt(i1 %c) {
  call void @f()
  %r = select i1 %c, i8 0, i8 1
  ret i8 %r
}

; the call with stronger attributes is executed in both paths
define i8 @src2(i1 %c) {
  %x = call i8 @g() memory(write)
  br i1 %c, label %then, label %else

then:
  %a = call i8 @g() memory(none)
  br label %exit

else:
  %b = call i8 @g() memory(none)
  br label %exit

exit:
  %r = phi i8 [ %a, %then ], [ %b, %else ]
  ret i8 %r
}

define i8 @tgt2(i1 %c) {
  %x = call i8 @g() memory(write)
  ret i8 %x
}
