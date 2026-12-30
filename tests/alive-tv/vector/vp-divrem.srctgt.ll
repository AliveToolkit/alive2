; -7 op 2 gives a different result for each operation

define { <2 x i8>, <2 x i8>, <2 x i8>, <2 x i8> } @src() {
  ret { <2 x i8>, <2 x i8>, <2 x i8>, <2 x i8> } { <2 x i8> splat (i8 -3), <2 x i8> splat (i8 124), <2 x i8> splat (i8 -1), <2 x i8> splat (i8 1) }
}

define { <2 x i8>, <2 x i8>, <2 x i8>, <2 x i8> } @tgt() {
  %sdiv = call <2 x i8> @llvm.vp.sdiv.v2i8(<2 x i8> splat (i8 -7), <2 x i8> splat (i8 2), <2 x i1> splat (i1 true), i32 2)
  %udiv = call <2 x i8> @llvm.vp.udiv.v2i8(<2 x i8> splat (i8 -7), <2 x i8> splat (i8 2), <2 x i1> splat (i1 true), i32 2)
  %srem = call <2 x i8> @llvm.vp.srem.v2i8(<2 x i8> splat (i8 -7), <2 x i8> splat (i8 2), <2 x i1> splat (i1 true), i32 2)
  %urem = call <2 x i8> @llvm.vp.urem.v2i8(<2 x i8> splat (i8 -7), <2 x i8> splat (i8 2), <2 x i1> splat (i1 true), i32 2)
  %r0 = insertvalue { <2 x i8>, <2 x i8>, <2 x i8>, <2 x i8> } poison, <2 x i8> %sdiv, 0
  %r1 = insertvalue { <2 x i8>, <2 x i8>, <2 x i8>, <2 x i8> } %r0, <2 x i8> %udiv, 1
  %r2 = insertvalue { <2 x i8>, <2 x i8>, <2 x i8>, <2 x i8> } %r1, <2 x i8> %srem, 2
  %r3 = insertvalue { <2 x i8>, <2 x i8>, <2 x i8>, <2 x i8> } %r2, <2 x i8> %urem, 3
  ret { <2 x i8>, <2 x i8>, <2 x i8>, <2 x i8> } %r3
}
