; TEST-ARGS: -src-unroll=1
; Unrolling the inner loop sends a backedge to #sink; unrolling the outer
; loop must not treat that edge as a loop exit (used to add a phi to #sink).

define i32 @src(i32 noundef %n) {
entry:
  br label %outer

outer:
  %r = phi i32 [ 0, %entry ], [ 0, %inner.latch ]
  %done = icmp eq i32 %n, 0
  br i1 %done, label %exit, label %inner.latch

inner.latch:
  br i1 false, label %inner.body, label %outer

inner.body:
  br label %inner.latch

exit:
  ret i32 %r
}

define i32 @tgt(i32 noundef %n) {
entry:
  %c = icmp eq i32 %n, 0
  br i1 %c, label %a, label %b

a:
  ret i32 0

b:
  ret i32 0
}
