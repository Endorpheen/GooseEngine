extern fn getrusage(who:i32,data:i64)->i32;
extern fn getpid()->i32;
extern fn dlopen(name:i64,mode:i64)->i64;
extern fn dlsym(lib:i64,name:i64)->i64;
type InitFn=c_fnptr()->i32;
type DeviceFn=c_fnptr(i64,i64)->i32;
type ProcessFn=c_fnptr(i64,i64,i64)->i32;
// Fixed histogram in 10 us bins, with overflow tracked separately.
var histogram:u32[32768];
var timedFrames:i64=0;
var lastStamp:f64=0.0;
var sumSquares:f64=0.0;
var longest:f64=0.0;
var sumWall:f64=0.0;
var late:i64=0;
var cpuStart:f64=0.0;
var loadQuery:u64=0;
var loadHandle:i64=0;
var loadData:i64=0;
var nextLoad:f64=0.0;
var gpuLoad:i64=0;
var gpuSamples:i64=0;
var queryPool:i64=0;
var queryStorage:i64=0;
var stampScale:f64=0.0;
var gpuTime:f64=0.0;
var gpuCount:i64=0;
extern fn vkCreateQueryPool(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkDestroyQueryPool(a:i64,b:i64,c:i64);
extern fn vkCmdResetQueryPool(a:i64,b:i64,c:i64,d:i64);
extern fn vkCmdWriteTimestamp(a:i64,b:i64,c:i64,d:i64);
extern fn vkGetQueryPoolResults(a:i64,b:i64,c:i64,d:i64,e:i64,f:i64,g:i64,h:i64)->i32;
fn initStamps(props:i64){
    if bench==0{return;}
    var ns:f32=0.0;
    memcpy(unsafe_c_bits(unsafe_c_address<c_ptr<f32>>(ns)) as i64,addr(props+720),4);
    stampScale=ns as f64;
    let info=record(11);put(info+20,2);put(info+24,2);
    queryStorage=record(0);
    if vkCreateQueryPool(device,addr(info),0,addr(queryStorage))==0{queryPool=read64(queryStorage);}
}
fn readStamps(){
    if queryPool==0{return;}
    if vkGetQueryPoolResults(device,queryPool,0,2,16,addr(queryStorage),8,1)==0{
        gpuTime+=(read64(queryStorage+8)-read64(queryStorage)) as f64*stampScale;gpuCount+=1;
    }
}
fn cpuTime()->f64{
    clock_gettime(2,addr(0));return read64(0) as f64+(read64(8) as f64)*0.000000001;
}
type UtilQuery=c_fnptr(i64,i64)->i32;
fn initMetrics(){
    loadData=record(0);
    let lib=dlopen(cs("libnvidia-ml.so.1\0"),1);
    if lib==0{return;}
    let init=dlsym(lib,cs("nvmlInit_v2\0"));let dev=dlsym(lib,cs("nvmlDeviceGetHandleByIndex_v2\0"));
    if init==0 || dev==0{return;}
    let start=unsafe_c_fnptr<InitFn>(unsafe_c_ptr<c_ptr<void>>(init as u64));
    let handle=unsafe_c_fnptr<DeviceFn>(unsafe_c_ptr<c_ptr<void>>(dev as u64));
    if start()!=0 || handle(0,addr(loadData))!=0{return;}
    loadHandle=read64(loadData);loadQuery=dlsym(lib,cs("nvmlDeviceGetUtilizationRates\0")) as u64;
}
fn startTimer(){
    var i:i64=0;while i<10{accumulated[i]=0.0;i+=1;}
    cpuStart=cpuTime();lastStamp=now();nextLoad=lastStamp+0.25;gpuTime=0.0;gpuCount=0;
}
fn tickTimer(){
    let t=now();let us=(t-lastStamp)*1000000.0;lastStamp=t;
    let bin=minf(32767.0,us*0.1) as i64;
    histogram[bin]=histogram[..][bin]+1;timedFrames+=1;
    sumSquares+=us*us;sumWall+=us;longest=maxf(longest,us);
    if us>16666.6667 {late+=1;}
    if t>=nextLoad && loadQuery!=0{
        let query=unsafe_c_fnptr<UtilQuery>(unsafe_c_ptr<c_ptr<void>>(loadQuery));
        if query(loadHandle,addr(loadData))==0 {gpuLoad+=get(loadData);gpuSamples+=1;}
        nextLoad=t+0.25;
    }
}
fn quantile(n:i64)->i64{
    var i:i64=0;var seen:i64=0;
    while i<32768{seen+=histogram[..][i] as i64;if seen*100>=timedFrames*n{return i*10+5;}i+=1;}
    return 0;
}
fn reportMetrics(){
    logNum("Simulation us %ld\n\0",stageCost(1));logNum("Mixer us %ld\n\0",stageCost(2));logNum("Boss mesh us %ld\n\0",stageCost(3));logNum("Other mesh us %ld\n\0",stageCost(4));logNum("Submit and wait us %ld\n\0",stageCost(5));logNum("Display us %ld\n\0",stageCost(6));
    let mean=sumWall/(timedFrames as f64);
    logNum("CPU pct x100 %ld\n\0",((cpuTime()-cpuStart)*10000000000.0/sumWall) as i64);
    if gpuSamples>0{logNum("GPU device pct x100 %ld\n\0",gpuLoad*100/gpuSamples);logNum("NVML samples %ld\n\0",gpuSamples);}
    if gpuCount>0{logNum("GPU command us %ld\n\0",(gpuTime/((gpuCount as f64)*1000.0)) as i64);logNum("Timestamp pairs %ld\n\0",gpuCount);}
    logNum("p50 us %ld\n\0",quantile(50));logNum("p95 us %ld\n\0",quantile(95));logNum("p99 us %ld\n\0",quantile(99));
    logNum("Worst us %ld\n\0",longest as i64);logNum("Stddev us %ld\n\0",sqrt(maxf(0.0,sumSquares/(timedFrames as f64)-mean*mean)) as i64);
    logNum("Over 16.67 ms %ld\n\0",late);
}
var accumulated:f64[10];
var markTime:f64=0.0;
fn mark(index:i64){
    if bench==0{return;}
    let clock=now();
    if index>0{accumulated[index]+=clock-markTime;}
    markTime=clock;
}
fn stageCost(index:i64)->i64{return (accumulated[index]*1000000.0/(timedFrames as f64)) as i64;}
