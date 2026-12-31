; TEST-ARGS: -passes=loop-deletion -tv-check-pass=LoopDeletion

; The deletion of a loop must be verified right after the pass that did it
define i32 @f(i32 %n, i32 %x) {
entry:
  br label %loop

loop:
  %i = phi i32 [ 0, %entry ], [ %i.next, %loop ]
  %i.next = add nuw i32 %i, 1
  %c = icmp ult i32 %i.next, %n
  br i1 %c, label %loop, label %exit

exit:
  %r = add i32 %x, 1
  ret i32 %r
}
