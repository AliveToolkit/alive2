; Running a function at a vscale outside its vscale_range is UB, so the
; target may not narrow vscale_range even if nothing observes vscale.

; ERROR: Source is more defined than target

define i32 @src(i32 %x) vscale_range(1,4) {
  ret i32 %x
}

define i32 @tgt(i32 %x) vscale_range(2,4) {
  ret i32 %x
}
