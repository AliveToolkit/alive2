; TEST-ARGS: --single-vscale=2

; both indices are multiplied by vscale, since the subvectors are scalable, so
; this splits %v into halves and puts it back together

define <vscale x 4 x i32> @src(<vscale x 4 x i32> %v) {
  ret <vscale x 4 x i32> %v
}

define <vscale x 4 x i32> @tgt(<vscale x 4 x i32> %v) {
  %lo = call <vscale x 2 x i32> @llvm.vector.extract.nxv2i32.nxv4i32(<vscale x 4 x i32> %v, i64 0)
  %hi = call <vscale x 2 x i32> @llvm.vector.extract.nxv2i32.nxv4i32(<vscale x 4 x i32> %v, i64 2)
  %r0 = call <vscale x 4 x i32> @llvm.vector.insert.nxv4i32.nxv2i32(<vscale x 4 x i32> poison, <vscale x 2 x i32> %lo, i64 0)
  %r1 = call <vscale x 4 x i32> @llvm.vector.insert.nxv4i32.nxv2i32(<vscale x 4 x i32> %r0, <vscale x 2 x i32> %hi, i64 2)
  ret <vscale x 4 x i32> %r1
}
