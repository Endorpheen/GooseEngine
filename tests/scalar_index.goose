var values:u32[262144];
fn sample(i:i64)->u32{return values[i];}
fn main(){values[12]=64;let check=sample(12);}
