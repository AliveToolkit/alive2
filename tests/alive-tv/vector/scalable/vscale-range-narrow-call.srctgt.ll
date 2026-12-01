; Neither function uses vscale itself, but the target still may not narrow
; vscale_range, here with a callee that may observe vscale.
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
