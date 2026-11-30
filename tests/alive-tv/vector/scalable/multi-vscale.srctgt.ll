; Without --single-vscale, scalable code is checked at every vscale from 1
; up to the default cap that the source's vscale_range allows.
; CHECK-NOT: ERROR:
; CHECK: 6 correct transformations
; CHECK: 0 incorrect transformations
; CHECK: 0 failed-to-prove transformations

define i64 @src_vscale() vscale_range(1,16) {
  %v = call i64 @llvm.vscale.i64()
  %m = mul i64 %v, 4
  ret i64 %m
}
define i64 @tgt_vscale() vscale_range(1,16) {
  %v = call i64 @llvm.vscale.i64()
  %m = shl i64 %v, 2
  ret i64 %m
}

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

define <vscale x 2 x i8> @src_zero(<vscale x 2 x i8> %x) {
  %r = and <vscale x 2 x i8> %x, zeroinitializer
  ret <vscale x 2 x i8> %r
}
define <vscale x 2 x i8> @tgt_zero(<vscale x 2 x i8> %x) {
  ret <vscale x 2 x i8> zeroinitializer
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

; with vscale_range(4,4), only vscale = 4 is checked
define i64 @src_exact() vscale_range(4,4) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}
define i64 @tgt_exact() vscale_range(4,4) {
  ret i64 4
}
