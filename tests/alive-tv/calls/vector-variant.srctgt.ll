; ERROR: Couldn't prove the correctness of the transformation
declare void @f(i32)
declare void @vf(<2 x i32>)

define void @src(i32 %a, i32 %b) {
  call void @f(i32 %a) #0
  call void @f(i32 %b) #0
  ret void
}

define void @tgt(i32 %a, i32 %b) {
  %v0 = insertelement <2 x i32> poison, i32 %a, i32 0
  %v1 = insertelement <2 x i32> %v0, i32 %b, i32 1
  call void @vf(<2 x i32> %v1)
  ret void
}

attributes #0 = { nounwind willreturn memory(none) "vector-function-abi-variant"="_ZGV_LLVM_N2v_f(vf)" }
