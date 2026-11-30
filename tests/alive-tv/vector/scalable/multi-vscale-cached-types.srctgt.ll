; Types are shared across functions. A type fixed up for an earlier function's
; vscale must not pin vscale when combined with a new type in a later function.
; Each pair below is wrong at exactly one vscale.
; CHECK: 1 correct transformations
; CHECK: 3 incorrect transformations
; CHECK: 0 failed-to-prove transformations

define <vscale x 4 x i32> @src_init(<vscale x 4 x i32> %x) {
  ret <vscale x 4 x i32> %x
}
define <vscale x 4 x i32> @tgt_init(<vscale x 4 x i32> %x) {
  ret <vscale x 4 x i32> %x
}

define i64 @src_wrong1(<vscale x 4 x i32> %x) {
  %b = bitcast <vscale x 4 x i32> %x to <vscale x 8 x i16>
  %e = extractelement <vscale x 8 x i16> %b, i64 0
  %z = zext i16 %e to i64
  %m = and i64 %z, 0
  %v = call i64 @llvm.vscale.i64()
  %r = add i64 %v, %m
  ret i64 %r
}
define i64 @tgt_wrong1(<vscale x 4 x i32> %x) {
  %b = bitcast <vscale x 4 x i32> %x to <vscale x 8 x i16>
  %e = extractelement <vscale x 8 x i16> %b, i64 0
  %z = zext i16 %e to i64
  %m = and i64 %z, 0
  %v = call i64 @llvm.vscale.i64()
  %c = icmp eq i64 %v, 1
  %w = select i1 %c, i64 0, i64 %v
  %r = add i64 %w, %m
  ret i64 %r
}

define i64 @src_wrong2(<vscale x 4 x i32> %x) {
  %b = bitcast <vscale x 4 x i32> %x to <vscale x 16 x i8>
  %e = extractelement <vscale x 16 x i8> %b, i64 0
  %z = zext i8 %e to i64
  %m = and i64 %z, 0
  %v = call i64 @llvm.vscale.i64()
  %r = add i64 %v, %m
  ret i64 %r
}
define i64 @tgt_wrong2(<vscale x 4 x i32> %x) {
  %b = bitcast <vscale x 4 x i32> %x to <vscale x 16 x i8>
  %e = extractelement <vscale x 16 x i8> %b, i64 0
  %z = zext i8 %e to i64
  %m = and i64 %z, 0
  %v = call i64 @llvm.vscale.i64()
  %c = icmp eq i64 %v, 2
  %w = select i1 %c, i64 0, i64 %v
  %r = add i64 %w, %m
  ret i64 %r
}

define i64 @src_wrong4(<vscale x 4 x i32> %x) {
  %b = bitcast <vscale x 4 x i32> %x to <vscale x 2 x i64>
  %e = extractelement <vscale x 2 x i64> %b, i64 0
  %m = and i64 %e, 0
  %v = call i64 @llvm.vscale.i64()
  %r = add i64 %v, %m
  ret i64 %r
}
define i64 @tgt_wrong4(<vscale x 4 x i32> %x) {
  %b = bitcast <vscale x 4 x i32> %x to <vscale x 2 x i64>
  %e = extractelement <vscale x 2 x i64> %b, i64 0
  %m = and i64 %e, 0
  %v = call i64 @llvm.vscale.i64()
  %c = icmp eq i64 %v, 4
  %w = select i1 %c, i64 0, i64 %v
  %r = add i64 %w, %m
  ret i64 %r
}
