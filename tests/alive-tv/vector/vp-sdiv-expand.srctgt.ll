; TEST-ARGS: --disable-undef-input
; how LLVM's ExpandVectorPredication lowers this

define <2 x i8> @src(<2 x i8> %a, <2 x i8> %b, <2 x i1> %m, i32 %evl) {
  %r = call <2 x i8> @llvm.vp.sdiv.v2i8(<2 x i8> %a, <2 x i8> %b, <2 x i1> %m, i32 %evl)
  ret <2 x i8> %r
}

define <2 x i8> @tgt(<2 x i8> %a, <2 x i8> %b, <2 x i1> %m, i32 %evl) {
  %ins = insertelement <2 x i32> poison, i32 %evl, i64 0
  %splat = shufflevector <2 x i32> %ins, <2 x i32> poison, <2 x i32> zeroinitializer
  %evlmask = icmp ult <2 x i32> <i32 0, i32 1>, %splat
  %mask = select <2 x i1> %evlmask, <2 x i1> %m, <2 x i1> zeroinitializer
  %fr = freeze <2 x i1> %mask
  %safe = select <2 x i1> %fr, <2 x i8> %b, <2 x i8> splat (i8 1)
  %r = sdiv <2 x i8> %a, %safe
  ret <2 x i8> %r
}
