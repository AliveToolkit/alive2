; ERROR: Source is more defined than target
; %p may point to a valid block

declare ptr @g()
declare void @exit() noreturn

define void @src() {
  %p = call ptr @g()
  store i8 1, ptr %p
  call void @exit()
  unreachable
}

define void @tgt() {
  %p = call ptr @g()
  unreachable
}
