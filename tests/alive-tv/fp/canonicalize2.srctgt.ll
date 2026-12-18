; XFAIL: Value mismatch
; FIXME: canonicalize must quiet SNaNs, but we allow it to return them unchanged

define i1 @src(float noundef %x) {
  ret i1 true
}

define i1 @tgt(float noundef %x) {
  %y = call float @llvm.canonicalize(float %x)
  %quiet = call i1 @llvm.is.fpclass(float %y, i32 2)
  %isnan = fcmp une float %x, %x
  %not_nan = xor i1 %isnan, 1
  %or = or i1 %not_nan, %quiet
  ret i1 %or
}

declare float @llvm.canonicalize(float)
declare i1 @llvm.is.fpclass(float, i32)
