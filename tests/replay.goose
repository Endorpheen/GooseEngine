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
