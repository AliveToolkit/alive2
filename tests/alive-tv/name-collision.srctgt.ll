; ERROR: Value mismatch

define i32 @src(i32 %0, i32 %"#0") {
  %r = sub i32 %0, %"#0"
  ret i32 %r
}

define i32 @tgt(i32 %0, i32 %.0) {
  ret i32 0
}
