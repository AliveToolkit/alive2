define <2 x float> @src(i1 %c) {
  br i1 %c, label %t, label %f

t:
  br label %m

f:
  br label %m

m:
  %p = phi nnan <2 x float> [ <float 0x7FF8000000000000, float 1.0>, %t ], [ <float 0.0, float 1.0>, %f ]
  ret <2 x float> %p
}

define <2 x float> @tgt(i1 %c) {
  ret <2 x float> <float 0.0, float 1.0>
}
