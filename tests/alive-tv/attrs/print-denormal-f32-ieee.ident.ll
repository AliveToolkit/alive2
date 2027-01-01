define float @fn(float %x) denormal_fpenv(preservesign, float: ieee) {
  ret float %x
}

; CHECK: denormal-fp-math=preserve-sign,preserve-sign denormal-fp-math-f32=ieee,ieee
