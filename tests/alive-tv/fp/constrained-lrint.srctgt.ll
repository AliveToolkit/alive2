define i32 @src_dynamic() strictfp {
  %r = call i32 @llvm.experimental.constrained.lrint.i32.f32(float 2.0, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret i32 %r
}

define i32 @tgt_dynamic() strictfp {
  ret i32 2
}

define i32 @src_upward() strictfp {
  %r = call i32 @llvm.experimental.constrained.lrint.i32.f32(float 1.5, metadata !"round.upward", metadata !"fpexcept.strict")
  ret i32 %r
}

define i32 @tgt_upward() strictfp {
  ret i32 2
}

define i32 @src_downward() strictfp {
  %r = call i32 @llvm.experimental.constrained.lrint.i32.f32(float 1.5, metadata !"round.downward", metadata !"fpexcept.strict")
  ret i32 %r
}

define i32 @tgt_downward() strictfp {
  ret i32 1
}
