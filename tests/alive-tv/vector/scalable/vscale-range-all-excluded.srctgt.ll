; At every vscale in src's vscale_range the vector would have more than 65535
; elements, so no vscale can be checked; that's not a type error.
; SKIP-IDENTITY
; CHECK: Could not check vscale = 1024
; ERROR: No vscale in the source's vscale_range could be checked

define <vscale x 128 x i8> @src(<vscale x 128 x i8> %x) vscale_range(1024,1024) {
  ret <vscale x 128 x i8> %x
}

define <vscale x 128 x i8> @tgt(<vscale x 128 x i8> %x) vscale_range(1024,1024) {
  %y = add <vscale x 128 x i8> %x, zeroinitializer
  ret <vscale x 128 x i8> %y
}
