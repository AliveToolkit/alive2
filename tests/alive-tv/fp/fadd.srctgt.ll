define float @src(float nofpclass(snan) %a) strictfp {
  %ret = call float @llvm.experimental.constrained.fsub.f32(float %a, float 0.0, metadata !"round.upward", metadata !"fpexcept.strict")
  ret float %ret
}

define float @tgt(float nofpclass(snan) %a) strictfp {
  ret float %a
}

declare float @llvm.experimental.constrained.fsub.f32(float, float, metadata, metadata)
