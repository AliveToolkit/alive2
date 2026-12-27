define void @src(ptr %pp) {
  %p = load ptr, ptr %pp, !dereferenceable_or_null !{i64 4}
  ret void
}

define void @tgt(ptr %pp) {
  %p = load ptr, ptr %pp, !dereferenceable_or_null !{i64 4}
  %c = icmp eq ptr %p, null
  br i1 %c, label %nop, label %deref
nop:
  ret void
deref:
  %v = load i32, ptr %p, align 1
  ret void
}
