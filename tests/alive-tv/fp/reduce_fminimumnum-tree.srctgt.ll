; TEST-ARGS: -disable-undef-input -disable-poison-input

define float @src(<4 x float> %x) {
  %r = call nsz float @llvm.vector.reduce.fminimumnum.v4f32(<4 x float> %x)
  ret float %r
}

define float @tgt(<4 x float> %x) {
  %lo = shufflevector <4 x float> %x, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %hi = shufflevector <4 x float> %x, <4 x float> poison, <2 x i32> <i32 2, i32 3>
  %m = call nsz <2 x float> @llvm.minimumnum.v2f32(<2 x float> %lo, <2 x float> %hi)
  %m0 = extractelement <2 x float> %m, i32 0
  %m1 = extractelement <2 x float> %m, i32 1
  %r = call nsz float @llvm.minimumnum.f32(float %m0, float %m1)
  ret float %r
}
