define <2 x float> @src(i1 %c, <2 x float> %a, <2 x float> %b) {
entry:
  br i1 %c, label %t, label %m

t:
  br label %m

m:
  %p = phi <2 x float> [ %a, %t ], [ %b, %entry ]
  ret <2 x float> %p
}

define <2 x float> @tgt(i1 %c, <2 x float> %a, <2 x float> %b) {
entry:
  br i1 %c, label %t, label %m

t:
  br label %m

m:
  %p = phi nnan <2 x float> [ %a, %t ], [ %b, %entry ]
  ret <2 x float> %p
}

; ERROR: Target is more poisonous than source
