declare i64 @hex(i64) memory(read)

define i64 @foo(i64 %x){
        %ret = call i64 @hex(i64 %x)
        ret i64 %ret
}
