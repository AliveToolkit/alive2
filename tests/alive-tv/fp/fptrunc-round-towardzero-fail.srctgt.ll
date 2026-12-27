; ERROR: Value mismatch

define half @src() {
  %r = call half @llvm.fptrunc.round.f16.f32(float 0x3FF0020100000000, metadata !"round.towardzero")
  ret half %r
}

define half @tgt() {
  ret half 0xH3C01
}
