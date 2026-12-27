fn main(){
 let p=record(1);
 wide(p,1234567890123);
 logNum("value %ld\n\0",read64(p));
 logNum("clock %ld\n\0",now() as i64);
 logNum("sin %ld\n\0",(sin(1.0)*100.0) as i64);
}
