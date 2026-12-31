declare {ptr, i64} @__size_returning_new(i64)
declare {ptr, i64} @other(i64) allocsize(0)

define {ptr, i64} @src(i64 %n) {
  %r = call {ptr, i64} @__size_returning_new(i64 10) allocsize(0)
  ret {ptr, i64} %r
}

define {ptr, i64} @tgt(i64 %n) {
  %r = call {ptr, i64} @__size_returning_new(i64 10)
  ret {ptr, i64} %r
}

define {ptr, i64} @src1(i64 %n) {
  %a = add i64 %n, 0
  %r = call {ptr, i64} @other(i64 %a)
  ret {ptr, i64} %r
}

define {ptr, i64} @tgt1(i64 %n) {
  %r = call {ptr, i64} @other(i64 %n)
  ret {ptr, i64} %r
}
