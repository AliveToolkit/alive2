; TEST-ARGS: -disable-undef-input

; the last lane is lane 2 * vscale - 1
define i8 @src_last(<vscale x 2 x i8> %x) {
  %r = call <vscale x 2 x i8> @llvm.vector.reverse.nxv2i8(<vscale x 2 x i8> %x)
  %e = extractelement <vscale x 2 x i8> %r, i64 0
  ret i8 %e
}
define i8 @tgt_last(<vscale x 2 x i8> %x) {
  %v = call i64 @llvm.vscale.i64()
  %n = shl i64 %v, 1
  %i = sub i64 %n, 1
  %e = extractelement <vscale x 2 x i8> %x, i64 %i
  ret i8 %e
}

define <vscale x 2 x i8> @src_splat(i8 %x) {
  %i = insertelement <vscale x 2 x i8> poison, i8 %x, i64 0
  %s = shufflevector <vscale x 2 x i8> %i, <vscale x 2 x i8> poison, <vscale x 2 x i32> zeroinitializer
  %r = add <vscale x 2 x i8> %s, splat (i8 1)
  ret <vscale x 2 x i8> %r
}
define <vscale x 2 x i8> @tgt_splat(i8 %x) {
  %y = add i8 %x, 1
  %i = insertelement <vscale x 2 x i8> poison, i8 %y, i64 0
  %s = shufflevector <vscale x 2 x i8> %i, <vscale x 2 x i8> poison, <vscale x 2 x i32> zeroinitializer
  ret <vscale x 2 x i8> %s
}

; a scalable stride is the minimum stride times vscale
define ptr @src_gep(ptr %p) {
  %q = getelementptr <vscale x 2 x i32>, ptr %p, i64 1
  ret ptr %q
}
define ptr @tgt_gep(ptr %p) {
  %v = call i64 @llvm.vscale.i64()
  %n = shl i64 %v, 3
  %q = getelementptr i8, ptr %p, i64 %n
  ret ptr %q
}

; the size of the padding between predicates depends on vscale
define <vscale x 2 x i1> @src_pad_array(ptr %p) {
  %a = load [3 x <vscale x 2 x i1>], ptr %p, align 1
  %r = extractvalue [3 x <vscale x 2 x i1>] %a, 2
  ret <vscale x 2 x i1> %r
}
define <vscale x 2 x i1> @tgt_pad_array(ptr %p) {
  %q = getelementptr <vscale x 2 x i1>, ptr %p, i64 2
  %r = load <vscale x 2 x i1>, ptr %q, align 1
  ret <vscale x 2 x i1> %r
}

define void @src_pad_struct(ptr %p, <vscale x 4 x i1> %x, <vscale x 4 x i1> %y) {
  %a = insertvalue { <vscale x 4 x i1>, <vscale x 4 x i1> } poison, <vscale x 4 x i1> %x, 0
  %b = insertvalue { <vscale x 4 x i1>, <vscale x 4 x i1> } %a, <vscale x 4 x i1> %y, 1
  store { <vscale x 4 x i1>, <vscale x 4 x i1> } %b, ptr %p, align 1
  ret void
}
define void @tgt_pad_struct(ptr %p, <vscale x 4 x i1> %x, <vscale x 4 x i1> %y) {
  %v = call i64 @llvm.vscale.i64()
  %q = getelementptr i8, ptr %p, i64 %v
  store <vscale x 4 x i1> %y, ptr %q, align 1
  store <vscale x 4 x i1> %x, ptr %p, align 1
  ret void
}

define <vscale x 4 x i1> @src_pad_deinterleave(<vscale x 4 x i1> %x, <vscale x 4 x i1> %y) {
  %i = call <vscale x 8 x i1> @llvm.vector.interleave2.nxv8i1(<vscale x 4 x i1> %x, <vscale x 4 x i1> %y)
  %d = call { <vscale x 4 x i1>, <vscale x 4 x i1> } @llvm.vector.deinterleave2.nxv8i1(<vscale x 8 x i1> %i)
  %r = extractvalue { <vscale x 4 x i1>, <vscale x 4 x i1> } %d, 1
  ret <vscale x 4 x i1> %r
}
define <vscale x 4 x i1> @tgt_pad_deinterleave(<vscale x 4 x i1> %x, <vscale x 4 x i1> %y) {
  ret <vscale x 4 x i1> %y
}
