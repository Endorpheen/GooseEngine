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
var stampCount:i64=8;var gpuWindows:f64[1024];var windowSize:i64=60;
var effectBase:i64=0;var effectWindows:f64[640];var peakEffects:f64[5];
var peakRefitAge:i64=0;var peakPrepNs:f64=0.0;
var slowGpu:f64[6];var slowGpuIndex:i64=0;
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
    if !profiling{return;}
    var ns:f32=0.0;
    memcpy(unsafe_c_bits(unsafe_c_address<c_ptr<f32>>(ns)) as i64,addr(props+720),4);
    stampScale=ns as f64;
    stampCount=8;if option("GOOSE_GPU_WINDOWS\0",0)!=0{stampCount=12;}
    if rayMode!=0 && option("GOOSE_GPU_PREP\0",0)!=0{stampCount=18;}
    effectBase=0;
    if option("GOOSE_GPU_EFFECTS\0",0)!=0{
        if stampCount<12{stampCount=12;}
        effectBase=stampCount;stampCount+=4;
    }
    let info=record(11);put(info+20,2);put(info+24,stampCount);
    queryStorage=record(0);
    if vkCreateQueryPool(device,addr(info),0,addr(queryStorage))==0{queryPool=read64(queryStorage);}
}
// The fence completes and is sampled before the next BLAS decision.
// Bucket the whole preparation interval, including skinning and hit data.
var buildSamples:i64=0;var updateSamples:i64=0;
var buildTotal:f64=0.0;var updateTotal:f64=0.0;
var buildPeak:f64=0.0;var updatePeak:f64=0.0;
fn readStamps(){
    if queryPool==0{return;}
    if vkGetQueryPoolResults(device,queryPool,0,stampCount,stampCount*8,addr(queryStorage),8,1)==0{
        gpuTime+=(read64(queryStorage+56)-read64(queryStorage)) as f64*stampScale;gpuCount+=1;
        if stampCount>8{accumulateWindow(gpuCount-1);}
        if rayMode!=0{
            let prep=stampSpan(0,1);
            if stampCount>=18{recordPrep(refitAge==0);}
            if refitAge==0{
                buildSamples+=1;buildTotal+=prep;buildPeak=maxf(buildPeak,prep);
            }else{
                updateSamples+=1;updateTotal+=prep;updatePeak=maxf(updatePeak,prep);
            }
        }
        var i:i64=1;while i<8{
            let ns=((read64(queryStorage+i*8)-read64(queryStorage+i*8-8)) as f64)*stampScale;
            buckets[i]+=ns;phasePeak[i]=maxf(phasePeak[i],ns);i+=1;
        }
    }
}
fn cpuTime()->f64{
    clock_gettime(2,addr(0));return read64(0) as f64+(read64(8) as f64)*0.000000001;
}
type UtilQuery=c_fnptr(i64,i64)->i32;
fn initMetrics(){
    beginProfile();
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
    startProfile();
    var i:i64=0;while i<12{accumulated[i]=0.0;i+=1;}
    cpuStart=cpuTime();lastStamp=now();nextLoad=lastStamp+0.25;gpuTime=0.0;gpuCount=0;
}
fn tickTimer(){
    let t=now();let us=(t-lastStamp)*1000000.0;lastStamp=t;
    let bin=minf(32767.0,us*0.1) as i64;
    histogram[bin]=histogram[..][bin]+1;timedFrames+=1;
    sumSquares+=us*us;sumWall+=us;longest=maxf(longest,us);
    if us>16666.6667 {late+=1;}
    noteFrame(us);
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
    reportProfile();
}
var accumulated:f64[12];
var markTime:f64=0.0;
fn mark(index:i64){
    if !profiling{return;}
    let clock=now();
    if index>0{latest[index]=clock-markTime;accumulated[index]+=clock-markTime;}
    markTime=clock;
}
fn stageCost(index:i64)->i64{return (accumulated[index]*1000000.0/(timedFrames as f64)) as i64;}
var buckets:f64[8];
var phasePeak:f64[8];
var hostPeak:f64[12];
var latest:f64[12];
var waitBegin:f64=0.0;
var lastRoute:f64=0.0;
// The larger exact low-rate statistic uses ceil(16384 / 100) intervals.
// Retain the slowest prefix in descending order at full precision.
var slowIntervals:f64[164];
fn retainInterval(frame:i64,us:f64){
    if frame<=0 || frame>16384{return;}
    var j=frame-1;
    if j>=164{
        if us<=slowIntervals[..][163]{return;}
        j=163;
    }
    while j>0 && slowIntervals[..][j-1]<us{
        slowIntervals[j]=slowIntervals[..][j-1];j-=1;
    }
    slowIntervals[j]=us;
}
var routePeak:f64=0.0;
var peakIndex:i64=0;
var worstStages:f64[12];
var startMinor:i64=0;var startMajor:i64=0;
var usageSlot:i64=0;
var over50:i64=0;


var routes:i64=0;
var profiling:bool=false;
var profileTrace:bool=false;
fn beginProfile(){
    usageSlot=record(0);
    profileTrace=option("GOOSE_TRACE\0",0)!=0;
}
fn startProfile(){
    clearDeadlines();
    buildSamples=0;updateSamples=0;buildTotal=0.0;updateTotal=0.0;buildPeak=0.0;updatePeak=0.0;
    if stampCount>=18{var j:i64=0;while j<14{prepStages[j]=0.0;j+=1;}}
    slowGpu[0]=0.0;slowGpuIndex=0;
    if effectBase!=0{var e:i64=0;while e<effectWindows.len{effectWindows[e]=0.0;e+=1;}}
    if stampCount>8{var k:i64=0;while k<1024{gpuWindows[k]=0.0;k+=1;}}
    transferTime=0.0;transfers=0;
    var i:i64=0;while i<8{buckets[i]=0.0;phasePeak[i]=0.0;i+=1;}
    i=0;while i<12{hostPeak[i]=0.0;latest[i]=0.0;i+=1;}
    routes=0;routePeak=0.0;
    getrusage(0,addr(usageSlot));startMinor=read64(usageSlot+64);startMajor=read64(usageSlot+72);
}
fn stageMark(i:i64){
    if queryPool!=0{vkCmdWriteTimestamp(commands,8192,queryPool,i);}
}
fn waitStart(){if profiling{waitBegin=now();}}
fn waitEnd(index:i64){
    if !profiling{return;}
    let dt=now()-waitBegin;
    latest[index]=dt;accumulated[index]+=dt;
}
fn noteFrame(us:f64){
    retainInterval(timedFrames,us);
    if us>50000.0{over50+=1;}
    latest[9]=lastRoute;lastRoute=0.0;
    var i:i64=1;
    while i<12{
        if latest[i]>hostPeak[i]{hostPeak[i]=latest[i];}
        if us>=longest{worstStages[i]=latest[i];peakIndex=timedFrames;}
        i+=1;
    }
    if profileTrace && (us>25000.0 || latest[9]>0.002){
        logNum("Slow frame %ld\n\0",timedFrames);
        logNum("Interval us %ld\n\0",us as i64);logNum("Route us %ld\n\0",(latest[9]*1000000.0) as i64);
        logNum("Simulation us %ld\n\0",(latest[1]*1000000.0) as i64);
        logNum("Waiting us %ld\n\0",((latest[7]+latest[8])*1000000.0) as i64);
    }
}
fn slowRate(divisor:i64)->i64{
    let take=(timedFrames+divisor-1)/divisor;
    if timedFrames==0{return 0;}
    if timedFrames>16384{
        var j:i64=32767;var need=take;var totalUs:f64=0.0;
        while need>0 && j>=0{var n=histogram[..][j] as i64;if n>need{n=need;}totalUs+=((j*10+5)*n) as f64;need-=n;j-=1;}
        return ((take as f64)*100000000.0/totalUs) as i64;
    }
    var sum:f64=0.0;var i:i64=0;while i<take{sum+=slowIntervals[..][i];i+=1;}
    return ((take as f64)*100000000.0/sum) as i64;
}
fn reportProfile(){
    getrusage(0,addr(usageSlot));
    logNum("Minor faults %ld\n\0",read64(usageSlot+64)-startMinor);
    logNum("Major faults %ld\n\0",read64(usageSlot+72)-startMajor);
    if timedFrames>0{
        logNum("1pct low FPS x100 %ld\n\0",slowRate(100));logNum("0.1pct low FPS x100 %ld\n\0",slowRate(1000));
    }
    logNum("Over 50 ms %ld\n\0",over50);logNum("Worst frame %ld\n\0",peakIndex);
    logNum("Navigation builds %ld\n\0",routes);logNum("Navigation max us %ld\n\0",(routePeak*1000000.0) as i64);
    logNum("Max frame navigation us %ld\n\0",(worstStages[9]*1000000.0) as i64);
    logNum("Max frame simulation us %ld\n\0",(worstStages[1]*1000000.0) as i64);
    logNum("Max frame geometry us %ld\n\0",((worstStages[3]+worstStages[4])*1000000.0) as i64);
    logNum("Max frame submit us %ld\n\0",(worstStages[5]*1000000.0) as i64);
    logNum("Max frame display us %ld\n\0",(worstStages[6]*1000000.0) as i64);
    logNum("Present avg us %ld\n\0",stageCost(10));logNum("Present peak us %ld\n\0",(hostPeak[10]*1000000.0) as i64);
    logNum("GPU wait avg us %ld\n\0",stageCost(7));logNum("GPU wait max us %ld\n\0",(hostPeak[7]*1000000.0) as i64);
    logNum("Acquire and display wait avg us %ld\n\0",stageCost(8));
    if gpuCount>0{
        if transfers>0{logNum("Async copy us %ld\n\0",(transferTime/((transfers as f64)*1000.0)) as i64);logNum("Async copies %ld\n\0",transfers);}
        logNum("GPU build and RT data us %ld\n\0",gpuStage(1));logNum("GPU probes and cull us %ld\n\0",gpuStage(2));
        if buildSamples>0{
            logNum("GPU rebuild samples %ld\0",buildSamples);logNum(" prep mean us %ld\0",(buildTotal/(1000.0*(buildSamples as f64))) as i64);logNum(" max us %ld\n\0",(buildPeak/1000.0) as i64);
        }
        if updateSamples>0{
            logNum("GPU refit samples %ld\0",updateSamples);logNum(" prep mean us %ld\0",(updateTotal/(1000.0*(updateSamples as f64))) as i64);logNum(" max us %ld\n\0",(updatePeak/1000.0) as i64);
        }
        logNum("GPU shadow map us %ld\n\0",gpuStage(3));logNum("GPU HDR and rays us %ld\n\0",gpuStage(4));
        logNum("GPU pyramid us %ld\n\0",gpuStage(5));logNum("GPU post us %ld\n\0",gpuStage(6));
        logNum("GPU transfer us %ld\n\0",gpuStage(7));logNum("GPU HDR and rays max us %ld\n\0",(phasePeak[4]/1000.0) as i64);
        if stampCount>=18{reportPrep(0,buildSamples);reportPrep(7,updateSamples);}
        if stampCount>8{reportWindows();}
    }
}
fn gpuStage(i:i64)->i64{return (buckets[i]/(1000.0*(gpuCount as f64))) as i64;}

// The four optional markers subdivide the HDR interval [3,4]. Report
// completed GPU samples only, independent of host/display queue latency.
fn stampSpan(start:i64,end:i64)->f64{
    return ((read64(queryStorage+end*8)-read64(queryStorage+start*8)) as f64)*stampScale;
}
fn accumulateWindow(frame:i64){
    recordDeadline(stampSpan(0,7),rayMode!=0 && refitAge==0);
    let p=(frame/windowSize)*8;if p>=1024{return;}
    let v=gpuWindows[..];let duration=stampSpan(0,7);
    if effectBase!=0{
        let at=(frame/windowSize)*5;var start:i64=11;var j:i64=0;
        while j<5{
            var stop=effectBase+j;if j==4{stop=4;}
            let elapsed=stampSpan(start,stop);
            effectWindows[at+j]=effectWindows[..][at+j]+elapsed;
            if duration>slowGpu[..][0]{peakEffects[j]=elapsed;}
            start=stop;j+=1;
        }
    }
    if duration>slowGpu[..][0]{
        peakRefitAge=refitAge;peakPrepNs=stampSpan(0,1);
        slowGpuIndex=frame+1;slowGpu[0]=duration;slowGpu[1]=stampSpan(3,8);slowGpu[2]=stampSpan(8,9);
        slowGpu[3]=stampSpan(9,10);slowGpu[4]=stampSpan(10,11);slowGpu[5]=stampSpan(11,4);
    }
    gpuWindows[p]=v[p]+duration;
    gpuWindows[p+1]=v[p+1]+stampSpan(3,8);
    gpuWindows[p+2]=v[p+2]+stampSpan(8,9);
    gpuWindows[p+3]=v[p+3]+stampSpan(9,10);
    gpuWindows[p+4]=v[p+4]+stampSpan(10,11);
    gpuWindows[p+5]=v[p+5]+stampSpan(11,4);
    if duration>1000000000.0/60.0{gpuWindows[p+6]=v[p+6]+1.0;}
    gpuWindows[p+7]=maxf(v[p+7],duration);
}
fn reportEffects(v:const f64[:],divisor:f64){
    logNum(" transition %ld\0",(v[0]/divisor) as i64);logNum(" gas %ld\0",(v[1]/divisor) as i64);
    logNum(" beams %ld\0",(v[2]/divisor) as i64);logNum(" precipitation %ld\0",(v[3]/divisor) as i64);
    logNum(" end %ld\n\0",(v[4]/divisor) as i64);
}
fn reportWindows(){
    reportDeadlines();
    if rayMode!=0{logNum("Peak GPU frame BLAS age %ld\0",peakRefitAge);logNum(" prep us %ld\n\0",(peakPrepNs/1000.0) as i64);}
    let peak=slowGpu[..];logNum("Peak GPU sample %ld\0",slowGpuIndex);
    logNum(" total us %ld\0",(peak[0]/1000.0) as i64);logNum(" depth %ld\0",(peak[1]/1000.0) as i64);
    logNum(" dynamic %ld\0",(peak[2]/1000.0) as i64);logNum(" static %ld\0",(peak[3]/1000.0) as i64);
    logNum(" liquid %ld\0",(peak[4]/1000.0) as i64);logNum(" effects %ld\n\0",(peak[5]/1000.0) as i64);
    if effectBase!=0{logNum("Peak effects us at %ld\0",slowGpuIndex);reportEffects(peakEffects[..],1000.0);}
    var first:i64=0;
    while first<gpuCount{
        let p=(first/windowSize)*8;
        if p>=1024{logNum("GPU samples outside windows %ld\n\0",gpuCount-first);return;}
        var count=gpuCount-first;if count>windowSize{count=windowSize;}
        let divisor=1000.0*(count as f64);let v=gpuWindows[..];
        logNum("GPU samples %ld-\0",first+1);logNum("%ld\0",first+count);
        logNum(" mean us %ld\0",(v[p]/divisor) as i64);logNum(" max %ld\0",(v[p+7]/1000.0) as i64);
        logNum(" depth %ld\0",(v[p+1]/divisor) as i64);logNum(" dynamic %ld\0",(v[p+2]/divisor) as i64);
        logNum(" static %ld\0",(v[p+3]/divisor) as i64);logNum(" liquid %ld\0",(v[p+4]/divisor) as i64);
        logNum(" effects %ld\0",(v[p+5]/divisor) as i64);logNum(" late %ld\n\0",v[p+6] as i64);
        if effectBase!=0{
            let at=(first/windowSize)*5;logNum("Effects us from %ld\0",first+1);
            reportEffects(effectWindows[at..at+5],divisor);
        }
        first+=count;
    }
}

// Timestamps 12 through 17 subdivide the original preparation interval.
// Keep full builds separate from refits to expose periodic spikes.
var prepStages:f64[14];
fn recordPrep(rebuilding:bool){
    var base:i64=7;if rebuilding{base=0;}
    var start:i64=0;var i:i64=0;
    while i<7{
        var stop=12+i;if i==6{stop=1;}
        prepStages[base+i]=prepStages[..][base+i]+stampSpan(start,stop);
        start=stop;i+=1;
    }
}
fn reportPrep(base:i64,count:i64){
    if count==0{return;}
    let divisor=1000.0*(count as f64);let values=prepStages[..];
    if base==0{logNum("GPU build breakdown samples %ld\0",count);}
    else{logNum("GPU refit breakdown samples %ld\0",count);}
    logNum(" mean us upload %ld\0",(values[base]/divisor) as i64);
    logNum(" skin %ld\0",(values[base+1]/divisor) as i64);
    logNum(" hits %ld\0",(values[base+2]/divisor) as i64);
    if joinedBuilds{
        let combined=values[base+3]+values[base+4]+values[base+5];
        logNum(" combined bottom %ld\0",(combined/divisor) as i64);
    }else{
        logNum(" plume and static %ld\0",(values[base+3]/divisor) as i64);
        logNum(" dynamic %ld\0",(values[base+4]/divisor) as i64);
        logNum(" suffix %ld\0",(values[base+5]/divisor) as i64);
    }
    logNum(" top %ld\n\0",(values[base+6]/divisor) as i64);
}

// Keep all successful samples, including those beyond the rolling report.
// Rows distinguish deadline outcomes for updates and full BLAS builds.
const gpuBudgetNs:f64=1000000000.0/60.0;
var deadlines:f64[72];
fn clearDeadlines(){
    var i:i64=0;while i<deadlines.len{deadlines[i]=0.0;i+=1;}
}
fn recordDeadline(duration:f64,rebuild:bool){
    var row:i64=0;if rebuild{row=36;}if duration>gpuBudgetNs{row+=18;}
    let v=deadlines[..];v[row]+=1.0;v[row+1]+=duration;v[row+2]+=maxf(0.0,duration-gpuBudgetNs);
    v[row+3]+=stampSpan(0,1);v[row+4]+=stampSpan(1,2);v[row+5]+=stampSpan(2,3);
    v[row+6]+=stampSpan(3,8);v[row+7]+=stampSpan(8,9);v[row+8]+=stampSpan(9,10);
    v[row+9]+=stampSpan(10,11);v[row+10]+=stampSpan(11,4);
    v[row+11]+=stampSpan(4,5);v[row+12]+=stampSpan(5,6);v[row+13]+=stampSpan(6,7);
    if effectBase!=0{
        v[row+14]+=stampSpan(11,effectBase);v[row+15]+=stampSpan(effectBase,effectBase+1);
        v[row+16]+=stampSpan(effectBase+1,effectBase+2);v[row+17]+=stampSpan(effectBase+2,4);
    }
}
fn reportDeadlines(){
    var row:i64=0;while row<72{
        let v=deadlines[row..row+18];row+=18;
        if v[0]==0.0{continue;}
        let d=v[0]*1000.0;
        var build:i64=0;if row>36{build=1;}
        logNum("GPU budget rebuild %ld\0",build);logNum(" late %ld\0",(row/18-1)%2);
        logNum(" samples %ld\0",v[0] as i64);logNum(" excess total us %ld\n\0",(v[2]/1000.0) as i64);
        logNum("Mean us %ld\0",(v[1]/d) as i64);logNum(" prep %ld\0",(v[3]/d) as i64);
        logNum(" cull and probes %ld\0",(v[4]/d) as i64);logNum(" shadows %ld\0",(v[5]/d) as i64);
        logNum(" depth %ld\0",(v[6]/d) as i64);logNum(" dynamic %ld\0",(v[7]/d) as i64);
        logNum(" static %ld\0",(v[8]/d) as i64);logNum(" liquid %ld\0",(v[9]/d) as i64);
        logNum(" effects %ld\0",(v[10]/d) as i64);logNum(" pyramid %ld\0",(v[11]/d) as i64);
        logNum(" post %ld\0",(v[12]/d) as i64);logNum(" transfer %ld\n\0",(v[13]/d) as i64);
        if effectBase!=0{
            logNum("Effects mean us transition %ld\0",(v[14]/d) as i64);logNum(" gas %ld\0",(v[15]/d) as i64);
            logNum(" beams %ld\0",(v[16]/d) as i64);logNum(" precipitation and end %ld\n\0",(v[17]/d) as i64);
        }
    }
}
