define <6 x i32> @src(<6 x i32> %v, <2 x i32> %s) {
  %r = call <6 x i32> @llvm.vector.insert.v6i32.v2i32(<6 x i32> %v, <2 x i32> %s, i64 2)
  ret <6 x i32> %r
}

define <6 x i32> @tgt(<6 x i32> %v, <2 x i32> %s) {
  %s0 = extractelement <2 x i32> %s, i64 0
  %s1 = extractelement <2 x i32> %s, i64 1
  %v0 = insertelement <6 x i32> %v, i32 %s0, i64 2
  %v1 = insertelement <6 x i32> %v0, i32 %s1, i64 3
  ret <6 x i32> %v1
}
