; TEST-ARGS: -passes=instsimplify -use-constant-int-for-fixed-length-splat
%struct = type { double, float }

define <4 x ptr> @f() {
  %gep = getelementptr %struct, <4 x ptr> zeroinitializer, i32 0, <4 x i32> <i32 1, i32 1, i32 1, i32 1>
  ret <4 x ptr> %gep
}
