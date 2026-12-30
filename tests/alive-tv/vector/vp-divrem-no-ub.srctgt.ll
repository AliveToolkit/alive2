define void @src() {
  ret void
}

define void @tgt() {
  ; zero divisor, but lane 0 is disabled and lane 1 is past evl
  call <2 x i8> @llvm.vp.udiv.v2i8(<2 x i8> splat (i8 8), <2 x i8> zeroinitializer, <2 x i1> <i1 false, i1 poison>, i32 1)
  ; disabled lanes aren't divided even if evl is too large
  call <2 x i8> @llvm.vp.udiv.v2i8(<2 x i8> splat (i8 8), <2 x i8> zeroinitializer, <2 x i1> zeroinitializer, i32 3)
  ; a poison mask is not UB by itself, and unsigned division doesn't overflow
  call <2 x i8> @llvm.vp.udiv.v2i8(<2 x i8> splat (i8 -128), <2 x i8> splat (i8 -1), <2 x i1> poison, i32 2)
  ret void
}
