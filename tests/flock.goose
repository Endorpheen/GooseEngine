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
fn tryWaves(period:f64){
    bossOnly=false;bench=1;startGame(false);spawnPeriod=period;
    var i:i64=0;var seen:i64=0;var peak:i64=0;var arrival:bool=false;
    while i<6000 && page==0 && !bossLive{
        if waveNo<=3{seen=seen|(1<<waveNo);}
        if waveNo==4{arrival=true;if killed!=12{finish(100);}}
        if survivors()>peak{peak=survivors();}
        if survivors()>5 || (killed<12 && attackCount!=0){finish(101);}
        if i%16==0{trigger=aimHunter()>=0;}
        matchTime+=0.008;combat(0.008);i+=1;
    }
    logNum("Spawn base ms %ld\n\0",(period*1000.0) as i64);
    logNum("Time to boss ms %ld\n\0",i*8);
    logNum("Peak simultaneous %ld\n\0",peak);
    logNum("Pelicans killed %ld\n\0",killed);
    logNum("Bites %ld\n\0",bites);
    logNum("Health %ld\n\0",health);
    if seen!=14 || !arrival || !bossLive || killed!=12 || survivors()!=0{finish(102);}
    trigger=false;
}
fn testFlock(){
    tryWaves(0.54);tryWaves(1.27);tryWaves(0.86);tryWaves(0.68);
    puts(cs("PASS bounded waves and gated arrival\0"));
    startGame(false);
    var i:i64=0;
    while i<1000 && page==0{matchTime+=0.008;combat(0.008);i+=1;}
    logNum("Idle bites %ld\n\0",bites);
    if bites==0 || health>=100 || bossLive || waveNo!=1{finish(103);}
    puts(cs("PASS hostile flock, damage and wave cap\0"));
}
