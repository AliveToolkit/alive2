define <4 x i1> @src_expand(i8 noundef %base, i8 noundef %n) {
  %m = call <4 x i1> @llvm.get.active.lane.mask.v4i1.i8(i8 %base, i8 %n)
  ret <4 x i1> %m
}
define <4 x i1> @tgt_expand(i8 noundef %base, i8 noundef %n) {
  %b = zext i8 %base to i32
  %l = zext i8 %n to i32
  %b.i = insertelement <4 x i32> poison, i32 %b, i64 0
  %b.s = shufflevector <4 x i32> %b.i, <4 x i32> poison, <4 x i32> zeroinitializer
  %l.i = insertelement <4 x i32> poison, i32 %l, i64 0
  %l.s = shufflevector <4 x i32> %l.i, <4 x i32> poison, <4 x i32> zeroinitializer
  %iv = add <4 x i32> %b.s, <i32 0, i32 1, i32 2, i32 3>
  %m = icmp ult <4 x i32> %iv, %l.s
  ret <4 x i1> %m
}

; lanes where base + i overflows are inactive
define <4 x i1> @src_overflow() {
  %m = call <4 x i1> @llvm.get.active.lane.mask.v4i1.i8(i8 254, i8 255)
  ret <4 x i1> %m
}
define <4 x i1> @tgt_overflow() {
  ret <4 x i1> <i1 true, i1 false, i1 false, i1 false>
}

; the lane index doesn't fit in the type of the arguments
define <8 x i1> @src_narrow() {
  %m = call <8 x i1> @llvm.get.active.lane.mask.v8i1.i2(i2 0, i2 3)
  ret <8 x i1> %m
}
define <8 x i1> @tgt_narrow() {
  ret <8 x i1> <i1 true, i1 true, i1 true, i1 false, i1 false, i1 false, i1 false, i1 false>
}

define <4 x i1> @src_zero(i32 noundef %base) {
  %m = call <4 x i1> @llvm.get.active.lane.mask.v4i1.i32(i32 %base, i32 0)
  ret <4 x i1> %m
}
define <4 x i1> @tgt_zero(i32 noundef %base) {
  ret <4 x i1> zeroinitializer
}

; a poison argument poisons every lane
define <4 x i1> @src_poison_base(i32 %n) {
  %m = call <4 x i1> @llvm.get.active.lane.mask.v4i1.i32(i32 poison, i32 %n)
  ret <4 x i1> %m
}
define <4 x i1> @tgt_poison_base(i32 %n) {
  ret <4 x i1> poison
}

define <4 x i1> @src_poison_n(i32 %base) {
  %m = call <4 x i1> @llvm.get.active.lane.mask.v4i1.i32(i32 %base, i32 poison)
  ret <4 x i1> %m
}
define <4 x i1> @tgt_poison_n(i32 %base) {
  ret <4 x i1> poison
}

; all lanes see the same value of an undef argument, so an active lane can't
; follow an inactive one
define i1 @src_undef(i32 noundef %n) {
  %m = call <4 x i1> @llvm.get.active.lane.mask.v4i1.i32(i32 undef, i32 %n)
  %f = freeze <4 x i1> %m
  %l0 = extractelement <4 x i1> %f, i64 0
  %l1 = extractelement <4 x i1> %f, i64 1
  %not.l0 = xor i1 %l0, true
  %r = and i1 %not.l0, %l1
  ret i1 %r
}
define i1 @tgt_undef(i32 noundef %n) {
  ret i1 false
}
