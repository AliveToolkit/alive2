; ERROR: Value mismatch

; the rounding mode is unknown

define i32 @src() strictfp {
  %r = call i32 @llvm.experimental.constrained.lrint.i32.f32(float 1.5, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret i32 %r
}

define i32 @tgt() strictfp {
  ret i32 2
}
