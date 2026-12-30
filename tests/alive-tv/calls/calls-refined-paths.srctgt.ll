define i32 @src1(i1 %c) {
  br i1 %c, label %a, label %b
a:
  %x = call i32 @f(i32 poison)
  br label %e
b:
  %y = call i32 @f(i32 42)
  br label %e
e:
  %r = phi i32 [ %x, %a ], [ %y, %b ]
  ret i32 %r
}
define i32 @tgt1(i1 %c) {
  %r = call i32 @f(i32 42)
  ret i32 %r
}

define i32 @src2(i1 %c) {
  %x = call i32 @f(i32 42)
  br i1 %c, label %a, label %b
a:
  %y = call i32 @f(i32 poison)
  ret i32 %x
b:
  ret i32 0
}
define i32 @tgt2(i1 %c) {
  br i1 %c, label %a, label %b
a:
  %x = call i32 @f(i32 42)
  ret i32 %x
b:
  ret i32 0
}

define i32 @src3(i1 %c) {
  br i1 %c, label %a, label %b
a:
  %x = call i32 @f(i32 poison)
  br label %e
b:
  %y = call i32 @f(i32 42)
  br label %e
e:
  %r = phi i32 [ %x, %a ], [ %y, %b ]
  ret i32 %r
}
define i32 @tgt3(i1 %c) {
  br i1 %c, label %a, label %b
a:
  %x = call i32 @f(i32 42)
  br label %e
b:
  %y = call i32 @f(i32 42)
  br label %e
e:
  %r = phi i32 [ %x, %a ], [ %y, %b ]
  ret i32 %r
}

declare i32 @f(i32) memory(none) nounwind willreturn
