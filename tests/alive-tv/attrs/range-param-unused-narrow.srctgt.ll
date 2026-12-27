; ERROR: Source is more defined than target

; Narrowing the range of an unused parameter makes tgt UB for 8 and 9.
define i8 @src(i8 noundef range(i8 4, 10) %x) {
  ret i8 0
}

define i8 @tgt(i8 noundef range(i8 4, 8) %x) {
  ret i8 0
}
