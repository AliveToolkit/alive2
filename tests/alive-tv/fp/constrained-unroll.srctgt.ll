; TEST-ARGS: -src-unroll=2 -tgt-unroll=2
; ERROR: Value mismatch

; unrolled constrained operations are still constrained

define double @src() strictfp {
entry:
  br label %loop

loop:
  %first = phi i1 [ true, %entry ], [ false, %loop ]
  %r = call double @llvm.experimental.constrained.minnum.f64(double 0x7FF0000000000001, double 1.0, metadata !"fpexcept.ignore")
  br i1 %first, label %loop, label %exit

exit:
  ret double %r
}

define double @tgt() strictfp {
  ret double 1.0
}
