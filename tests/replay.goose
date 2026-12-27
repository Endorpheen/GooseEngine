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
