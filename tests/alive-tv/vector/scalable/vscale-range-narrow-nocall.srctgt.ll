; ERROR: Function attributes not refined

define i32 @src(i32 %x) vscale_range(1,4) {
  ret i32 %x
}

define i32 @tgt(i32 %x) vscale_range(2,4) {
  ret i32 %x
}
