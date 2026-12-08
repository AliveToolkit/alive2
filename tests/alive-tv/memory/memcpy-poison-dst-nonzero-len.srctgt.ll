; memcpy with a non-constant len and a poison dst is UB if len != 0
; (the select on a poison condition yields poison, though its value is %p)

define void @src(ptr %p, ptr %q, i64 %n) {
  call void @llvm.memcpy.p0.p0.i64(ptr %p, ptr %q, i64 %n, i1 false)
  ret void
}

define void @tgt(ptr %p, ptr %q, i64 %n) {
  %d = select i1 poison, ptr %p, ptr %p
  call void @llvm.memcpy.p0.p0.i64(ptr %d, ptr %q, i64 %n, i1 false)
  ret void
}

declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)

; ERROR: Source is more defined than target
