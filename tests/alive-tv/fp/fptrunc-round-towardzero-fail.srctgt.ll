; ERROR: Value mismatch

; 1 + 2^-11 + 2^-20 lies just above the midpoint between the halfs 1.0 and
; 1 + 2^-10: toward zero it is 1.0, to nearest it is 1 + 2^-10

define half @src() {
  %r = call half @llvm.fptrunc.round.f16.f32(float 0x3FF0020100000000, metadata !"round.towardzero")
  ret half %r
}

define half @tgt() {
  ret half 0xH3C01
}
