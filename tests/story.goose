fn testStory(){
    bench=1;bossOnly=false;beginFilm(1);filmPreview=true;
    filmTime=3.0;filmCamera();if eyeY<24.0 || nightmare!=0.0{finish(123);}
    filmTime=14.0;filmCamera();if nightmare<0.5{finish(124);}
    filmTime=23.0;filmCamera();if eyeY>12.0{finish(125);}
    filmTime=42.01;filmCamera();if page!=0 || !active || film!=0 || bossLive{finish(126);}
    beginFilm(2);filmTime=9.0;filmCamera();if eyeY<24.0{finish(127);}
    keyAction(9);if page!=7 || film!=0{finish(128);}
    beginFilm(3);filmTime=12.0;filmCamera();if eyeY>2.0{finish(129);}
    keyAction(65);if page!=6 || film!=0{finish(130);}
    beginFilm(1);keyAction(36);if page!=0 || film!=0 || !active{finish(131);}
    filmPreview=false;
    if !exploring() || eyeX<46.0 || insideFinal(eyeX,eyeZ){finish(195);}
    puts(cs("PASS timed prologue, both outcomes and three skip keys\0"));
}
fn testJourney(){
    bench=1;bossOnly=false;startGame(false);trigger=false;pressed=false;
    if !exploring() || eyeX<46.0{finish(196);}
    var i:i64=0;while i<6000{
        if i==2000{eyeX=64.0;eyeZ=32.0;}
        if i==4000{eyeZ= -32.0;}
        encounterTick(0.008);i+=1;
    }
    if !exploring() || spawned!=0 || killed!=0 || attackCount!=0 || survivors()!=0{finish(197);}
    gamePath=cs("build/journey.sav\0");bench=0;saveGame();active=false;
    let f=fopen(gamePath,cs("rb\0"));if f==0{finish(198);}
    if fread(unsafe_c_bits(unsafe_c_address<c_ptr<f64>>(checkpoint[0])) as i64,8,114,f)!=114{finish(199);}fclose(f);
    bench=1;startGame(true);
    if !exploring() || eyeZ!= -32.0 || spawned!=0{finish(200);}
    puts(cs("PASS peaceful bath, garden and circus with exploration checkpoint\0"));
    startGame(false);i=0;
    while i<580 && spawned==0{
        walkToFinal();var remaining=1.0/60.0;
        while remaining>0.0{let dt=minf(remaining,0.008);matchTime+=dt;combat(dt);remaining-=dt;}
        if !insideFinal(eyeX,eyeZ) && (!exploring() || spawned!=0){finish(201);}i+=1;
    }
    keys[settings[16]]=false;keys[settings[18]]=false;
    if waveNo!=1 || spawned!=1 || bossLive || killed!=0{finish(202);}
    let wait=waveDelay;enterFinal();if wait!=waveDelay{finish(203);}
    storeFlock();clearFlock();restoreFlock();
    if waveNo!=1 || spawned!=1 || survivors()!=1{finish(204);}
    puts(cs("PASS crossing the marked final gate starts exactly one encounter and restores wave state\0"));
}
