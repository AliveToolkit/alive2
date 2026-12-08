; memmove with a non-constant len and a poison src is UB if len != 0
; (the select on a poison condition yields poison, though its value is %q)

define void @src(ptr %p, ptr %q, i64 %n) {
  call void @llvm.memmove.p0.p0.i64(ptr %p, ptr %q, i64 %n, i1 false)
  ret void
}

define void @tgt(ptr %p, ptr %q, i64 %n) {
  %s = select i1 poison, ptr %q, ptr %q
  call void @llvm.memmove.p0.p0.i64(ptr %p, ptr %s, i64 %n, i1 false)
  ret void
}

declare void @llvm.memmove.p0.p0.i64(ptr, ptr, i64, i1)

; ERROR: Source is more defined than target
