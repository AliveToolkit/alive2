; It's hard to prove the correctness for vscale = 1, but it's wrong for the rest
; SKIP-IDENTITY
; ERROR: Value mismatch

define i64 @src(i64 %a, i64 %b, i64 %c) {
  %v = call i64 @llvm.vscale.i64()
  %ab = mul i64 %a, %b
  %abc = mul i64 %ab, %c
  %q = udiv i64 %abc, 7919
  %is1 = icmp eq i64 %v, 1
  %r = select i1 %is1, i64 %q, i64 0
  ret i64 %r
}

define i64 @tgt(i64 %a, i64 %b, i64 %c) {
  %v = call i64 @llvm.vscale.i64()
  %bc = mul i64 %c, %b
  %abc = mul i64 %bc, %a
  %q = udiv i64 %abc, 7919
  %is1 = icmp eq i64 %v, 1
  %r = select i1 %is1, i64 %q, i64 1
  ret i64 %r
}
