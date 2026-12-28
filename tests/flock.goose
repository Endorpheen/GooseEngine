fn tryWaves(period:f64){
    bossOnly=false;bench=1;startGame(false);finalReplayStart();spawnPeriod=period;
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
    startGame(false);finalReplayStart();
    var i:i64=0;
    while i<1000 && page==0{matchTime+=0.008;combat(0.008);i+=1;}
    logNum("Idle bites %ld\n\0",bites);
    if bites==0 || health>=100 || bossLive || waveNo!=1{finish(103);}
    puts(cs("PASS hostile flock, damage and wave cap\0"));
}
fn testUtilities(){
    installLifts();resetUtilities();yaw=0.0;eyeX=0.0;eyeZ=31.01;vy=0.0;feet=0.0;grounded=true;
    var i:i64=0;
    while i<706{moveLifts(0.008);movePlayer(0.008,0.0,0.0,false);i+=1;}
    if absf(feet-6.0)>0.001{finish(104);}
    i=0;while i<81{moveLifts(0.008);movePlayer(0.008,1.0,0.0,false);i+=1;}
    if feet<5.99 || eyeZ<34.0{finish(105);}
    puts(cs("PASS lift carries player to upper deck and permits exit\0"));
    eyeX=22.64;eyeZ=2.0;feet=0.0;grounded=true;vy=0.0;liftClock[2]=0.0;solids[liftIDs[2]].y= -0.125;
    i=0;while i<581{moveLifts(0.008);movePlayer(0.008,0.0,0.0,false);i+=1;}
    if absf(feet-3.6)>0.01{finish(106);}
    i=0;while i<520{moveLifts(0.008);movePlayer(0.008,0.0,0.0,false);i+=1;}
    if absf(feet)>0.01{finish(107);}
    puts(cs("PASS moving platform ascent and descent\0"));
    eyeX=0.0;eyeZ= -10.0;page=0;health=100;damage=0.0;
    armorTick(0.01);armorTick(0.01);if armor!=45{finish(108);}
    hurt(30);if health!=90 || armor!=25{finish(109);}
    damage=0.0;hurt(60);if health!=55 || armor!=0{finish(110);}
    puts(cs("PASS armor pickup, absorption and depletion\0"));
}
fn testCampaign(){
    runEncounter(false);runEncounter(true);clearProgress();
}
fn runEncounter(relics:bool){
    bossOnly=false;bench=1;startGame(false);if relics{earnAll();}finalReplayStart();if relics && armor!=30{finish(227);}
    var n:i64=0;
    while n<2400 && page==0{
        recordedInput();
        var remaining=1.0/60.0;
        while remaining>0.0 && page==0{
            let dt=minf(0.008,remaining);matchTime+=dt;combat(dt);remaining-=dt;
        }
        n+=1;
    }
    logNum("Campaign frames %ld\n\0",n);logNum("Campaign pelicans %ld\n\0",killed);
    logNum("Campaign hits %ld\n\0",hits);logNum("Campaign health %ld\n\0",health);
    logNum("Campaign shots %ld\n\0",projectilesFired);
    if killed!=12 || page!=7 || bossHP!=0 || phase!=3 || health<=0{finish(132);}
    puts(cs("PASS full encounter from first spawn through Warden defeat\0"));
}
