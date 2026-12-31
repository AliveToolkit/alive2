; ERROR: Source is more defined than target
; @g may free the block
declare noalias ptr @other_alloc(i32) allockind("alloc,uninitialized") allocsize(0) "alloc-family"="other"

declare noalias ptr @third_alloc(i32) allockind("alloc,uninitialized") allocsize(0) "alloc-family"="third"
declare void @g(ptr)

define void @src() {
  %p = call nonnull ptr @other_alloc(i32 16)
  call void @g(ptr %p)
  ret void
}

define void @tgt() {
  %p = call nonnull ptr @third_alloc(i32 16)
  call void @g(ptr %p)
  ret void
}
