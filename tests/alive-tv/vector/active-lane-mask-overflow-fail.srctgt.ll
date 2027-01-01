; ERROR: Value mismatch

; the addition in tgt can wrap
define <4 x i1> @src(i8 noundef %base, i8 noundef %n) {
  %m = call <4 x i1> @llvm.get.active.lane.mask.v4i1.i8(i8 %base, i8 %n)
  ret <4 x i1> %m
}

define <4 x i1> @tgt(i8 noundef %base, i8 noundef %n) {
  %b.i = insertelement <4 x i8> poison, i8 %base, i64 0
  %b.s = shufflevector <4 x i8> %b.i, <4 x i8> poison, <4 x i32> zeroinitializer
  %n.i = insertelement <4 x i8> poison, i8 %n, i64 0
  %n.s = shufflevector <4 x i8> %n.i, <4 x i8> poison, <4 x i32> zeroinitializer
  %iv = add <4 x i8> %b.s, <i8 0, i8 1, i8 2, i8 3>
  %m = icmp ult <4 x i8> %iv, %n.s
  ret <4 x i1> %m
}
