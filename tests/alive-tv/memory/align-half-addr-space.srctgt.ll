; The alignment is half of the address space, so there's only one valid address.
; The last test has an even larger alignment.
target datalayout = "e-p:16:16"

declare void @f(ptr)
declare ptr @aligned_alloc(i16 allocalign, i16) allockind("alloc,uninitialized,aligned") allocsize(1) "alloc-family"="malloc"

define i16 @src() {
  %p = alloca i8, align 32768
  call void @f(ptr %p)
  %i = ptrtoint ptr %p to i16
  ret i16 %i
}

define i16 @tgt() {
  %p = alloca i8, align 32768
  call void @f(ptr %p)
  ret i16 -32768
}

define ptr @src1(i16 %x) {
  %align = and i16 -1, -32768
  %p = call ptr @aligned_alloc(i16 %align, i16 512)
  ret ptr %p
}

define ptr @tgt1(i16 %x) {
  %p = call ptr @aligned_alloc(i16 -32768, i16 512)
  ret ptr %p
}

define void @src2() {
  %p = alloca i8, align 65536
  call void @f(ptr %p)
  store i8 0, ptr %p
  ret void
}

define void @tgt2() {
  %p = alloca i8, align 65536
  call void @f(ptr %p)
  ret void
}
