; ERROR: Value mismatch
; the index counts elements, not subvectors
define <2 x i32> @src(<6 x i32> noundef %v) {
  %r = call <2 x i32> @llvm.vector.extract.v2i32.v6i32(<6 x i32> %v, i64 2)
  ret <2 x i32> %r
}

define <2 x i32> @tgt(<6 x i32> noundef %v) {
  %r = shufflevector <6 x i32> %v, <6 x i32> poison, <2 x i32> <i32 4, i32 5>
  ret <2 x i32> %r
}
