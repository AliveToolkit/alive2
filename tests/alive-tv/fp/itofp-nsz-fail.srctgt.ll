define float @src(i8 %x) {
  %r = sitofp i8 %x to float
  ret float %r
}

define float @tgt(i8 %x) {
  %r = sitofp nsz i8 %x to float
  ret float %r
}

; ERROR: Target's return value is more undefined
