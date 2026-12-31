; Types are shared between functions, but each function is checked with a
; different set of vscales.

define i64 @src_4() vscale_range(4,4) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}
define i64 @tgt_4() vscale_range(4,4) {
  ret i64 4
}

; lane 7 only exists if vscale >= 8
define i8 @src_8(<vscale x 1 x i8> %x) vscale_range(8,16) {
  %e = extractelement <vscale x 1 x i8> %x, i64 7
  ret i8 %e
}
define i8 @tgt_8(<vscale x 1 x i8> %x) vscale_range(8,16) {
  %r = call <vscale x 1 x i8> @llvm.vector.reverse.nxv1i8(<vscale x 1 x i8> %x)
  %v = call i64 @llvm.vscale.i64()
  %i = sub i64 %v, 8
  %e = extractelement <vscale x 1 x i8> %r, i64 %i
  ret i8 %e
}

define i8 @src_1(<vscale x 1 x i8> %x) vscale_range(1,1) {
  %r = call <vscale x 1 x i8> @llvm.vector.reverse.nxv1i8(<vscale x 1 x i8> %x)
  %e = extractelement <vscale x 1 x i8> %r, i64 0
  ret i8 %e
}
define i8 @tgt_1(<vscale x 1 x i8> %x) vscale_range(1,1) {
  %e = extractelement <vscale x 1 x i8> %x, i64 0
  ret i8 %e
}

; widening the range is fine, as src is only defined for the original range
define i64 @src_widen(<vscale x 1 x i8> %x) vscale_range(1,2) {
  %v = call i64 @llvm.vscale.i64()
  %r = and i64 %v, 3
  ret i64 %r
}
define i64 @tgt_widen(<vscale x 1 x i8> %x) vscale_range(1,16) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}

; vscale is only used in tgt, whose smallest vscale isn't supported by src
define i64 @src_tgt_only() vscale_range(8,8) {
  ret i64 8
}
define i64 @tgt_tgt_only() vscale_range(1,16) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}

define i64 @src_widen_min() vscale_range(8,16) {
  %v = call i64 @llvm.vscale.i64()
  %r = and i64 %v, 24
  ret i64 %r
}
define i64 @tgt_widen_min() vscale_range(1,16) {
  %v = call i64 @llvm.vscale.i64()
  ret i64 %v
}
