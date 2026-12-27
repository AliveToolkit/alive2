; %x is unused in src, but a value outside the range is still UB there, so tgt
; may assume the range.
define i8 @src(i8 noundef range(i8 4, 8) %x) {
  ret i8 0
}

define i8 @tgt(i8 noundef range(i8 4, 8) %x) {
  %d = sub i8 %x, 4
  %in = icmp ult i8 %d, 4
  call void @llvm.assume(i1 %in)
  ret i8 0
}

declare void @llvm.assume(i1)
