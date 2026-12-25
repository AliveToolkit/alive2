; TEST-ARGS: --disable-undef-input

define <2 x float> @src(<2 x i1> %m, <2 x float> %b) {
  %r = call nnan <2 x float> @llvm.vp.merge.v2f32(<2 x i1> %m, <2 x float> splat (float 0x7FF8000000000000), <2 x float> %b, i32 2)
  ret <2 x float> %r
}

define <2 x float> @tgt(<2 x i1> %m, <2 x float> %b) {
  ret <2 x float> %b
}
