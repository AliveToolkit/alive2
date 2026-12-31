target triple = "aarch64-unknown-linux-gnu"

define i16 @src(i8 noundef %a) {
  ret i16 0
}

define i16 @tgt(i8 noundef %a) {
  %x = sitofp i8 %a to half
  %nan = fdiv half %x, 0.0
  %i = bitcast half %nan to i16
  %payload = and i16 %i, 511
  ret i16 %payload
}
