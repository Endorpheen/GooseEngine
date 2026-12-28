// Linux x86-64 ABI. Addresses and non-dispatchable handles occupy eight bytes.
extern fn puts(s:i64)->i32;
extern fn printf(s:i64,x:i64)->i32;
extern "exit" fn finish(code:i32);
extern fn memcpy(dst:i64,src:i64,n:i64)->i64;
extern fn memset(dst:i64,c:i32,n:i64)->i64;
extern fn getenv(name:i64)->i64;
extern fn atoi(s:i64)->i32;
extern fn clock_gettime(id:i32,out:i64)->i32;
extern fn fopen(name:i64,mode:i64)->i64;
extern fn fwrite(data:i64,size:i64,count:i64,file:i64)->i64;
extern fn fclose(file:i64)->i32;
extern fn sin(x:f64)->f64;
extern fn cos(x:f64)->f64;
extern fn sqrt(x:f64)->f64;
extern fn floor(x:f64)->f64;
fn cs(s:const u8[:])->i64 { return unsafe_c_bits(unsafe_c_slice_data<c_ptr<const u8>>(s)) as i64; }
fn logNum(s:const u8[:],n:i64){ printf(cs(s),n); }
fn option(s:const u8[:],d:i64)->i64 {
    let v=getenv(cs(s));
    if v!=0 { return atoi(v) as i64; }
    return d;
}
// Zero-initialized arena for aligned driver records. Offsets are bytes.
const recordCapacity:i64=688128;
var mem:u32[172032];
var cursor:i64=16;
fn addr(o:i64)->i64 { return unsafe_c_bits(unsafe_c_address<c_ptr<u32>>(mem[0])) as i64 + o; }
fn put(o:i64,v:i64){mem[o/4]=v as u32;}
fn wide(o:i64,v:i64){put(o,v);put(o+4,v>>32);}
fn get(o:i64)->i64 {return mem[..][o/4] as i64;}
fn read64(o:i64)->i64 {return get(o)+(get(o+4)<<32);}
fn linkAt(o:i64,p:i64){wide(o,addr(p));}
fn record(kind:i64)->i64 {
    let o=cursor;
    cursor+=256;
    if cursor>recordCapacity {finish(90);}
    put(o,kind);
    return o;
}
fn now()->f64 {
    clock_gettime(1,addr(0));
    return (read64(0) as f64)+(read64(8) as f64)*0.000000001;
}
fn minf(a:f64,b:f64)->f64 {if a<b{return a;}return b;}
fn maxf(a:f64,b:f64)->f64 {if a>b{return a;}return b;}
fn clamp(a:f64,l:f64,h:f64)->f64 {return minf(h,maxf(a,l));}
// Copies between aligned Vulkan records stay inside the checked Goose array.
fn copyRecord(dst:i64,src:i64,bytes:i64){
    var i:i64=0;while i<bytes{put(dst+i,get(src+i));i+=4;}
}
fn clearRecord(dst:i64,bytes:i64){
    var i:i64=0;while i<bytes{put(dst+i,0);i+=4;}
}
