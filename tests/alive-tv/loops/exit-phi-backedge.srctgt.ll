; TEST-ARGS: -src-unroll=2 -tgt-unroll=2
; %v from loop l1 reaches %p in its exit block both via the exit edge and via
; the backedge of loop l2; the backedge entry must see the last iteration's %v.

define i32 @src(i32 %n) {
entry:
  br label %l1
l1:
  %i = phi i32 [ 0, %entry ], [ %i1, %l1 ]
  %v = add i32 %i, 100
  %i1 = add i32 %i, 1
  %c1 = icmp ult i32 %i1, %n
  %c2 = icmp ult i32 %i1, 2
  %c = and i1 %c1, %c2
  br i1 %c, label %l1, label %l2
l2:
  %p = phi i32 [ %v, %l1 ], [ %v, %l2 ]
  %k = phi i32 [ 0, %l1 ], [ %k1, %l2 ]
  %k1 = add i32 %k, 1
  %d = icmp ult i32 %k1, 2
  br i1 %d, label %l2, label %exit
exit:
  ret i32 %p
}
define i32 @tgt(i32 %n) {
  %c = icmp ult i32 %n, 2
  %r = select i1 %c, i32 100, i32 101
  ret i32 %r
}
