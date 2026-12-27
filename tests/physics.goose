fn main(){
    solid(0.0,-0.5,0.0,40.0,1.0,40.0);
    solid(0.0,2.0,2.0,4.0,4.0,1.0);
    solid(3.0,0.12,0.0,1.0,0.24,2.0);
    eyeZ=0.0;
    var i:i64=0;
    while i<100{movePlayer(0.008,1.0,0.0,false);i+=1;}
    if eyeZ>1.221 || eyeZ<1.17 {finish(21);}
    puts(cs("PASS wall\0"));
    eyeZ=0.0;i=0;
    while i<64 {movePlayer(0.008,0.0,1.0,false);i+=1;}
    if absf(feet-0.24)>0.001 {finish(22);}
    puts(cs("PASS step\0"));
    movePlayer(0.008,0.0,0.0,true);
    i=0;
    while i<45 {movePlayer(0.008,0.0,0.0,false);i+=1;}
    if feet<1.49 {finish(23);}
    while i<120 {movePlayer(0.008,0.0,0.0,false);i+=1;}
    if !grounded || absf(feet-0.24)>0.001 {finish(24);}
    puts(cs("PASS jump and landing\0"));
    eyeX=0.0;eyeZ=0.0;eyeY=1.72;
    actors[0].y=1.72;actors[0].z=4.0;
    shoot();i=0;
    while i<40 {updateActors(0.008,false);i+=1;}
    if hits!=0 || actors[1].life>0.0 {finish(25);}
    puts(cs("PASS projectile blocked by wall\0"));
    checkMixer();
    total=0;foundry();
    eyeX=0.0;eyeZ= -7.83;feet=0.0;vy=0.0;yaw=0.0;
    i=0;while i<573{movePlayer(0.008,0.0,1.0,false);i+=1;}
    logNum("Gallery X mm %ld\n\0",(eyeX*1000.0) as i64);
    if eyeX<25.0 || absf(feet-3.6)>0.001{finish(51);}
    puts(cs("PASS bridge, east doorway, 15 steps, gallery\0"));
    eyeX=0.0;eyeZ= -7.83;feet=0.0;vy=0.0;
    i=0;while i<301{movePlayer(0.008,-1.0,0.0,false);i+=1;}
    if eyeZ> -21.0 || feet>0.01{finish(52);}
    puts(cs("PASS lower hall beneath upper deck\0"));
    eyeX=0.0;eyeZ=7.83;feet=0.0;vy=0.0;
    i=0;while i<573{movePlayer(0.008,0.0,-1.0,false);i+=1;}
    if eyeX> -25.0 || absf(feet-3.6)>0.001{finish(53);}
    puts(cs("PASS west stairs and opposite bridge\0"));
    eyeX=8.0;eyeZ=19.5;feet=3.6;vy=0.0;
    i=0;while i<320{movePlayer(0.008,1.0,0.0,false);i+=1;}
    if eyeZ<33.0 || absf(feet-6.0)>0.01{finish(54);}
    puts(cs("PASS exhaust cathedral ascent to six metres\0"));
    eyeX= -8.0;eyeZ= -19.0;feet=0.0;vy=0.0;
    i=0;while i<362{movePlayer(0.008,-1.0,0.0,false);i+=1;}
    if eyeZ> -34.9 || feet>0.01{finish(55);}
    puts(cs("PASS lower coolant works bypass\0"));
    logNum("Collider count %ld\n\0",total);
    testEncounter();
    fightSequence();
    testFlock();
    testUtilities();
    testArsenal();
    testStory();
    testCampaign();
    testPacing();
    checkNarration();
    finish(0);
}
