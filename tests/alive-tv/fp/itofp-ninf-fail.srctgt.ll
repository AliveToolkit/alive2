define half @src(i32 %x) {
  %r = uitofp i32 %x to half
  ret half %r
}

define half @tgt(i32 %x) {
  %r = uitofp ninf i32 %x to half
  ret half %r
}

; ERROR: Target is more poisonous than source
