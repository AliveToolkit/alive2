; SKIP-IDENTITY
; The padding after a <vscale x 2 x i1> depends on vscale, which is only
; supported with a single vscale.
; ERROR: Struct layout depends on vscale

%triple = type { <vscale x 2 x i1>, <vscale x 2 x i1>, <vscale x 2 x i1> }

define <vscale x 2 x i1> @src(ptr %p) {
  %a = load %triple, ptr %p, align 1
  %r = extractvalue %triple %a, 2
  ret <vscale x 2 x i1> %r
}

define <vscale x 2 x i1> @tgt(ptr %p) {
  %a = load %triple, ptr %p, align 1
  %r = extractvalue %triple %a, 2
  ret <vscale x 2 x i1> %r
}
