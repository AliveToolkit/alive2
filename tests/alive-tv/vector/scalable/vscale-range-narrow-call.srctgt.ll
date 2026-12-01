; Neither function uses vscale itself, but the callee may, so the target may
; not narrow vscale_range.
; ERROR: Source is more defined than target

declare void @f()

define void @src() vscale_range(1,4) {
  call void @f()
  ret void
}

define void @tgt() vscale_range(2,4) {
  call void @f()
  ret void
}
