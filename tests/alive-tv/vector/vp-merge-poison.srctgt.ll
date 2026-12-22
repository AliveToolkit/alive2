; a poison mask lane only matters below evl

define <2 x i32> @src(<2 x i32> %a, <2 x i32> %b) {
  %r = call <2 x i32> @llvm.vp.merge.v2i32(<2 x i1> poison, <2 x i32> %a, <2 x i32> %b, i32 1)
  ret <2 x i32> %r
}

define <2 x i32> @tgt(<2 x i32> %a, <2 x i32> %b) {
  %r = insertelement <2 x i32> %b, i32 poison, i64 0
  ret <2 x i32> %r
}
