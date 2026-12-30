declare i8 @test()
@fptr = external global ptr

define i8 @src() {
  %p = load ptr, ptr @fptr, align 8
  %ret = call i8 %p(), !callees !0
  ret i8 %ret
}

define i8 @tgt() {
  %ret = call i8 @test()
  ret i8 %ret
}

!0 = !{ptr @test, ptr @test}

declare void @a()
declare void @b()

define void @src1(i1 %cond, ptr %fp) {
  br i1 %cond, label %then, label %else
then:
  call void %fp(), !callees !1
  br label %end
else:
  call void %fp()
  br label %end
end:
  ret void
}

define void @tgt1(i1 %cond, ptr %fp) {
  call void %fp()
  ret void
}

!1 = !{ptr @a, ptr @b}
