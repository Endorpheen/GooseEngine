struct Flight {duration:f64,left:f64,vy:f64}
fn sample()->f64{return 0.53;}
fn height()->f64{return 0.0;}
fn launch()->Flight{
    let y=height();
    let t=1.09+0.22*sample();
    var f=Flight{duration:t,left:0.0,vy:0.0};
    f.vy=y/t+4.905*t;
    f.left=t;
    return f;
}
extern fn printf(p:i64,x:i64)->i32;
fn logNum(s:const u8[:],n:i64){printf(unsafe_c_bits(unsafe_c_slice_data<c_ptr<const u8>>(s)) as i64,n);}
fn main(){
    let f=launch();
    logNum("duration us %ld\n\0",(f.duration*1000000.0) as i64);
    logNum("remaining us %ld\n\0",(f.left*1000000.0) as i64);
    logNum("velocity mm/s %ld\n\0",(f.vy*1000.0) as i64);
}
