extern fn atan2(y:f64,x:f64)->f64;
fn aimHunter()->i64{
    var distance:f64=1000.0;var index:i64= -1;var i:i64=0;
    while i<5{
        let h=flock[..][i];i+=1;
        if h.hp<=0{continue;}
        let x=h.x-eyeX;let z=h.z-eyeZ;let y=h.y-eyeY;
        let d=sqrt(x*x+z*z);
        if d<distance && cast(eyeX,eyeY,eyeZ,x,y,z,0.058)>=1.0 {
            index=i-1;distance=d;yaw=atan2(x,z);pitch=atan2(y,d);
        }
    }
    return index;
}
// Fixed input replay. Drive only the ordinary look, movement and fire controls.
fn recordedInput(){
    if page!=0{return;}
    if !bossLive{trigger=waveNo<=3 && aimHunter()>=0;return;}
    let x=actors[0].x-eyeX;let z=actors[0].z-eyeZ;
    yaw=atan2(x,z);pitch=atan2(actors[0].y-eyeY,sqrt(x*x+z*z));
    trigger=cast(eyeX,eyeY,eyeZ,x,actors[0].y-eyeY,z,0.07)>=1.0;
    keys[settings[17]]=state==3;
    keys[settings[19]]=state==1 && action<0.24 && eyeX<0.79;
    keys[settings[18]]=state==0 && eyeX>0.15;
}
// Fixed traversal under real collision, navigation, enemy and audio load.
fn traverseFrame(n:i64){
    keys[settings[16]]=false;keys[settings[17]]=false;
    keys[settings[18]]=false;keys[settings[19]]=false;trigger=false;
    yaw=0.0;pitch= -0.07;
    if n<16{keys[settings[17]]=true;}
    else if n<302{keys[settings[19]]=true;}
    else if n<582{keys[settings[16]]=true;}
    else if n<812{keys[settings[18]]=true;}
    else{keys[settings[17]]=true;}
    if n>290 && n<380{pitch= -0.77;}
}
extern fn XPutBackEvent(d:i64,ev:i64)->i32;
var motionEventCount:i64=0;
var inputEvents:i64=0;
fn queueMotion(){
    if motionEventCount==0 || display==0 || page!=0 || !captured{return;}
    // Model bursts in the client-side X queue without injecting global input.
    // The last event returns to center, keeping the camera route reproducible.
    clearRecord(event,192);put(event,6);wide(event+24,display);wide(event+32,window);
    var i:i64=0;
    while i<motionEventCount{
        put(event+64,displayW/2+i%13);put(event+68,displayH/2+i%5);
        XPutBackEvent(display,addr(event));i+=1;
    }
}
// Preserve the historical combat benchmark origin without affecting new games.
fn finalReplayStart(){
    eyeX=0.0;eyeZ= -6.4;feet=0.0;eyeY=1.72;vy=0.0;yaw=0.0;pitch=0.05;
    enterFinal();
}
// Take the southern doorway from the baths. Only movement inputs are driven.
fn walkToFinal(){
    yaw= -1.570796327;pitch=0.0;
    keys[settings[18]]=eyeZ> -10.0;
    keys[settings[16]]=eyeZ<= -10.0 && eyeX>10.9;
}
// Both observers receive the same input sequence. Only the sampled region
// changes. Compare all cells, not a few selected pixels or just the sum.
fn routeWeather(away:bool,ticks:i64){
    resetHydrology();runoffIce=0.0;groundPack=0.0;snowDepth=0.0;
    var k:i64=0;while k<ticks{
        let phase=k%120;
        var rain:f64=0.0;var air:f64= -9.0;
        if phase<32{rain=0.004;air=9.0;}
        if phase>=76{air=6.0;rain=0.001;}
        advanceWater(rain,0.00028,air);
        if away && k>3{
            if k%4==0{restoreView(267.0,487.0);}
        }else{restoreView(64.0,99.0);}
        k+=1;
    }
    waitWater();
}
var previewFrame:i64= -1;var reentryMode:i64=0;var crossingFrame:i64= -1;var restoreCost:f64=0.0;
var restoredIntervals:f64[8];
fn startReentry(){
    if reentryMode==0{return;}
    routeWeather(reentryMode==2,2404);
    if reentryMode==1{restoreView(64.0,60.0);}
    eyeX=64.0;eyeZ=52.0;feet=0.0;eyeY=1.72;yaw=0.0;pitch= -0.07;
    keys[settings[16]]=true;
}
fn returnWeather(n:i64){
    if previewFrame<0 && outdoorsVisible(){
        previewFrame=n;let begin=now();restoreView(eyeX,maxf(60.0,eyeZ));restoreCost=now()-begin;
    }
    if eyeZ<60.0{return;}
    if crossingFrame<0{
        crossingFrame=n;
        restoreView(eyeX,eyeZ);
        keys[settings[16]]=false;
    }
}
fn reportReentry(){
    let water=runoffColumn(eyeX,eyeZ);
    logNum("Local water depth mm %ld\n\0",(water.depth*1000.0) as i64);
    logNum("Eye above surface mm %ld\n\0",((eyeY-water.level)*1000.0) as i64);
    logNum("Reentry mode %ld\n\0",reentryMode);
    logNum("Preview frame %ld\n\0",previewFrame);
    logNum("Crossing frame %ld\n\0",crossingFrame);
    logNum("Window restore us %ld\n\0",(restoreCost*1000000.0) as i64);
    var i:i64=0;while i<8{
        logNum("Relative frame %ld\n\0",i-2);
        logNum("Frame interval us %ld\n\0",(restoredIntervals[i]*1000000.0) as i64);i+=1;
    }
}
