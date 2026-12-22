define <4 x i32> @src(<4 x i1> noundef %m, <4 x i32> noundef %a, <4 x i32> noundef %b) {
  %r = call <4 x i32> @llvm.vp.merge.v4i32(<4 x i1> %m, <4 x i32> %a, <4 x i32> %b, i32 3)
  ret <4 x i32> %r
}

define <4 x i32> @tgt(<4 x i1> noundef %m, <4 x i32> noundef %a, <4 x i32> noundef %b) {
  %r = select <4 x i1> %m, <4 x i32> %a, <4 x i32> %b
  ret <4 x i32> %r
}

; ERROR: Value mismatch
