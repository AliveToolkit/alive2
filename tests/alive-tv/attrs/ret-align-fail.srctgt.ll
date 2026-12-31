; ERROR: Target is more poisonous than source

declare ptr @f()

define ptr @src() {
  %p = call align 16 ptr @f()
  ret ptr %p
}

define ptr @tgt() {
  %p = call align 32 ptr @f()
  ret ptr %p
}
