define <4 x i32> @src(<4 x i32> %a, <4 x i32> %b) {
  %r = call <4 x i32> @llvm.vp.merge.v4i32(<4 x i1> zeroinitializer, <4 x i32> %a, <4 x i32> %b, i32 poison)
  ret <4 x i32> %r
}

define <4 x i32> @tgt(<4 x i32> %a, <4 x i32> %b) {
  ret <4 x i32> poison
}
