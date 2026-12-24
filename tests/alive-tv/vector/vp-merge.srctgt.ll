; TEST-ARGS: --disable-undef-input
; this is the actual example from LangRef
; https://llvm.org/docs/LangRef.html#llvm-vp-merge-intrinsics

define <4 x i32> @src(<4 x i1> %m, <4 x i32> %a, <4 x i32> %b, i32 %evl) {
  %r = call <4 x i32> @llvm.vp.merge.v4i32(<4 x i1> %m, <4 x i32> %a, <4 x i32> %b, i32 %evl)
  ret <4 x i32> %r
}

define <4 x i32> @tgt(<4 x i1> %m, <4 x i32> %a, <4 x i32> %b, i32 %evl) {
  %ins = insertelement <4 x i32> poison, i32 %evl, i64 0
  %splat = shufflevector <4 x i32> %ins, <4 x i32> poison, <4 x i32> zeroinitializer
  %evlmask = icmp ult <4 x i32> <i32 0, i32 1, i32 2, i32 3>, %splat
  %mask = select <4 x i1> %evlmask, <4 x i1> %m, <4 x i1> zeroinitializer
  %r = select <4 x i1> %mask, <4 x i32> %a, <4 x i32> %b
  ret <4 x i32> %r
}
