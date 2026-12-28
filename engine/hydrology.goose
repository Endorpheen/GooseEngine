// Fixed world-space catchments. One 8 m cell spans six terrain intervals.
// Liquid and solid stores are equivalent water depths measured in metres.
// The active camera is deliberately absent from regional integration.
const hydrologyStep:f64=0.25;
var watershedHeight:f32[16384];
var liquidMap:f32[16384];var frozenMap:f32[16384];var outflow:f32[16384];
var climateReady:bool=false;var pendingWater:bool=false;var snapshotStep:i64= -1;
var sourceRate:f64=0.0;var drainRate:f64=0.0;var waterAir:f64=0.0;
var worldRain:f64=0.0;var depositIntegral:f64=0.0;var totalInput:f64=0.0;var totalLoss:f64=0.0;
var edgeTransport:f64=0.0;var runoffViews:i64=0;
fn prepareBasins(){
    if climateReady{return;}
    var i:i64=0;while i<16384{
        let x= -444.0+8.0*((i%128) as f64);let z=56.0+8.0*((i/128) as f64);
        watershedHeight[i]=baseLandscape(x,z) as f32;i+=1;
    }
    climateReady=true;
}
fn transferWater(i:i64,j:i64){
    let a=liquidMap[..][i] as f64;let b=liquidMap[..][j] as f64;
    let h1=(watershedHeight[..][i] as f64)+(frozenMap[..][i] as f64)+a;
    let h2=(watershedHeight[..][j] as f64)+(frozenMap[..][j] as f64)+b;
    let flux=clamp((h1-h2)*0.024,-b*0.163,a*0.163);
    outflow[i]=outflow[..][i]-(flux as f32);outflow[j]=outflow[..][j]+(flux as f32);
    edgeTransport+=absf(flux)*64.0;
}
fn integrateRegions(){
    var i:i64=0;
    while i<16384{
        if i%128!=127{transferWater(i,i+1);}
        if i<16256{transferWater(i,i+128);}
        i+=1;
    }
    let incoming=sourceRate*hydrologyStep;let loss=drainRate*hydrologyStep;
    let change=waterAir*0.00072*hydrologyStep;
    var removed:f64=0.0;i=0;while i<16384{
        let available=(liquidMap[..][i] as f64)+(outflow[..][i] as f64)+incoming;
        let frozen=frozenMap[..][i] as f64;
        let thaw=clamp(change,-available,frozen);
        let evaporated=minf(available+thaw,loss);
        removed+=evaporated;liquidMap[i]=(available+thaw-evaporated) as f32;
        frozenMap[i]=(frozen-thaw) as f32;outflow[i]=0.0;i+=1;
    }
    totalInput+=incoming*1048576.0;totalLoss+=removed*64.0;waterSteps+=1;
}
fn storedWater()->f64{
    var depth:f64=0.0;var i:i64=0;
    while i<16384{depth+=(liquidMap[..][i] as f64)+(frozenMap[..][i] as f64);i+=1;}
    return depth*64.0;
}
export fn drainageWorker(ctx:c_ptr<void>)->c_ptr<void>{
    while true{
        waitSignal(hydroLane);if get(hydroLane+80)==0{break;}
        integrateRegions();sem_post(addr(hydroLane+32));
    }
    return ctx;
}
fn openHydrology(){
    prepareBasins();
    if option("GOOSE_THREADS\0",7)<7{return;}
    hydroLane=record(0);
    if sem_init(addr(hydroLane),0,0)!=0{return;}
    if sem_init(addr(hydroLane+32),0,0)!=0{sem_destroy(addr(hydroLane));return;}
    hydroWorker=pthread_create(addr(hydroLane+64),0,unsafe_c_callback<MixerEntry>(drainageWorker),null)==0;
    if !hydroWorker{sem_destroy(addr(hydroLane));sem_destroy(addr(hydroLane+32));}
    else{puts(cs("Parallel catchment worker\0"));}
}
fn waitWater(){
    if pendingWater{waitSignal(hydroLane+32);pendingWater=false;}
}
fn closeHydrology(){
    waitWater();if !hydroWorker{return;}
    put(hydroLane+80,0);sem_post(addr(hydroLane));pthread_join(read64(hydroLane+64),0);
    sem_destroy(addr(hydroLane));sem_destroy(addr(hydroLane+32));hydroWorker=false;
}
fn advanceWater(input:f64,loss:f64,air:f64){
    waitWater();sourceRate=input;drainRate=loss;waterAir=air;
    if hydroWorker{pendingWater=true;put(hydroLane+80,1);sem_post(addr(hydroLane));}
    else{integrateRegions();}
}
fn resetHydrology(){
    waitWater();prepareBasins();
    watershed=false;hydroClock=0.0;hydroRemainder=0.0;previousClimate= -1.0;
    runoffIce=0.0;wetCells=0;floodPeak=0.0;waterSteps=0;pendingMelt=0.0;
    soilMoisture=0.0;driftX=0.0;driftZ=0.0;snapshotStep= -1;runoffViews=0;
    totalInput=0.0;totalLoss=0.0;edgeTransport=0.0;depositIntegral=0.0;
    lastStrike= -1;soundDue= -1.0;flashes=0;
    var i:i64=0;while i<64{prints[i].depth=0.0;i+=1;}
    i=0;while i<16384{liquidMap[i]=0.0;frozenMap[i]=0.0;outflow[i]=0.0;i+=1;}
}
fn linearDepth(q:i64,map:const f32[:],u:f64,v:f64)->f64{
    let a=(map[q] as f64)*(1.0-u)+(map[q+1] as f64)*u;
    let b=(map[q+128] as f64)*(1.0-u)+(map[q+129] as f64)*u;
    return a+(b-a)*v;
}
fn regionDepth(x:f64,z:f64,map:const f32[:])->f64{
    let fx=clamp((x+444.0)/8.0,0.0,126.999999);
    let fz=clamp((z-56.0)/8.0,0.0,126.999999);
    let i=fx as i64;let j=fz as i64;
    return linearDepth(i+j*128,map,fx-(i as f64),fz-(j as f64));
}
fn restoreView(x:f64,z:f64){
    waitWater();
    let bx=(floor(x*0.75) as i64)-24;let bz=(floor((z-60.0)*0.75) as i64)-24;
    if watershed && bx==catchX && bz==catchZ && snapshotStep==waterSteps{return;}
    catchX=bx;catchZ=bz;watershed=true;snapshotStep=waterSteps;runoffViews+=1;
    var j=bz;while j<bz+49{
        var i=bx;while i<bx+49{
            let p=cellAddress(i,j);let wx=4.0*(i as f64)/3.0;let wz=60.0+4.0*(j as f64)/3.0;
            hydraulicBed[p]=groundHeight(wx,wz) as f32;
            waterMass[p]=(regionDepth(wx,wz,liquidMap[..])+regionDepth(wx,wz,frozenMap[..])) as f32;
            drainage[p]=0.0;i+=1;
        }
        j+=1;
    }
    let sx=4.0*((bx+24) as f64)/3.0;let sz=60.0+4.0*((bz+24) as f64)/3.0;
    let frozen=regionDepth(sx,sz,frozenMap[..]);let liquid=regionDepth(sx,sz,liquidMap[..]);
    runoffIce=frozen/maxf(0.0000001,frozen+liquid);
    var k:i64=0;while k<8{flowStep(0.046,0.0,0.0);k+=1;}
}
fn runWeather(t:f64){
    waitWater();rainRate=0.0;
    if film!=0 || !active{return;}
    let dt=clamp(t-hydroClock,0.0,0.12);hydroClock=t;
    worldRain=sat01((storm-0.31)*1.45)*(1.0-snowDepth);
    if thermalPreview!=0{worldRain=0.0;}
    soilMoisture=sat01(soilMoisture+dt*(0.26*worldRain-0.016*absf(breeze)-0.002*maxf(temperature,0.0)));
    if outdoorsVisible(){
        rainRate=worldRain;restoreView(eyeX,maxf(60.0,eyeZ));
    }else{watershed=false;}
    hydroRemainder+=dt;depositIntegral+=dt*worldRain*0.0039;
    if hydroRemainder>=hydrologyStep{
        hydroRemainder-=hydrologyStep;
        let input=(depositIntegral+pendingMelt)/hydrologyStep;
        depositIntegral=0.0;pendingMelt=0.0;
        advanceWater(input,0.00019+maxf(0.0,temperature)*0.000031,temperature);
    }
}
