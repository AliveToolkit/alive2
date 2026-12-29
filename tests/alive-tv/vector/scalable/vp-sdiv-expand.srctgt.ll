; TEST-ARGS: --disable-undef-input
; only the first two lanes are enabled, regardless of vscale

define <vscale x 2 x i8> @src(<vscale x 2 x i8> %a, <vscale x 2 x i8> %b, <vscale x 2 x i1> %m) {
  %r = call <vscale x 2 x i8> @llvm.vp.sdiv.nxv2i8(<vscale x 2 x i8> %a, <vscale x 2 x i8> %b, <vscale x 2 x i1> %m, i32 2)
  ret <vscale x 2 x i8> %r
}

define <vscale x 2 x i8> @tgt(<vscale x 2 x i8> %a, <vscale x 2 x i8> %b, <vscale x 2 x i1> %m) {
  %m0 = extractelement <vscale x 2 x i1> %m, i64 0
  %m1 = extractelement <vscale x 2 x i1> %m, i64 1
  %ins = insertelement <vscale x 2 x i1> zeroinitializer, i1 %m0, i64 0
  %mask = insertelement <vscale x 2 x i1> %ins, i1 %m1, i64 1
  %fr = freeze <vscale x 2 x i1> %mask
  %safe = select <vscale x 2 x i1> %fr, <vscale x 2 x i8> %b, <vscale x 2 x i8> splat (i8 1)
  %r = sdiv <vscale x 2 x i8> %a, %safe
  ret <vscale x 2 x i8> %r
}
