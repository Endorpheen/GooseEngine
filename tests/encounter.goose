fn testEncounter(){
    bench=1;
    resetBoss();page=0;health=100;bossHP=60;damage=0.0;feet=0.0;
    eyeX=0.0;eyeY=1.72;eyeZ= -6.4;
    bakeNavigation();findRoute(26.0,-7.75);
    if route[cell(0.0,0.0)]<0{finish(61);}
    var q=cell(0.0,0.0);var steps:i64=0;
    while q!=goalCell && steps<300{
        let b=route[q];
        if b<0 || blocked[b]{finish(62);}
        q=b;steps+=1;
    }
    if q!=goalCell{finish(63);}
    puts(cs("PASS navigation to upper gallery around obstacles\0"));
    bossTick(0.008);
    if !alert || !visible{finish(64);}
    lockAim();eyes(0.0);rayAttack(true);
    if health!=73{finish(65);}
    health=100;damage=0.0;eyeX=1.1;rayAttack(true);
    if health!=100{finish(66);}
    puts(cs("PASS acquired target, twin beam damage and lateral dodge\0"));
    let oldCount=total;
    solid(0.0,2.0,-3.0,4.0,4.0,0.24);
    eyeX=0.0;rayAttack(true);
    if health!=100 || beamZ[0]< -3.01 || beamZ[1]< -3.01{finish(67);}
    resetBoss();bossTick(0.008);
    if visible || alert{finish(68);}
    state=3;action=0.0;eyeZ= -2.95;bossTick(0.008);
    if health!=100{finish(69);}
    total=oldCount;
    puts(cs("PASS solid blocks detection, both beams and melee\0"));
    resetBoss();eyeZ= -2.33;state=3;action=0.0;bossTick(0.008);
    if health!=68{finish(70);}
    health=100;damage=0.0;bossHP=40;bossTick(0.008);
    if phase!=2{finish(71);}
    bossHP=20;bossTick(0.008);if phase!=3{finish(72);}
    puts(cs("PASS melee and three phases\0"));
    resetBoss();eyeZ= -9.0;bossHP=60;attackCount=1;
    var i:i64=0;while i<110{bossTick(0.008);i+=1;}
    if actors[0].z> -1.0{finish(73);}
    puts(cs("PASS physical pursuit\0"));
    health=39;eyeX=supplyX(0);eyeZ=supplyZ(0);service(0.01);service(0.01);
    if health!=77{finish(74);}
    eyeX=supplyX(1);reserve=0;service(0.01);if reserve!=36{finish(75);}
    puts(cs("PASS health and ammunition pickups with cooldown\0"));
    health=8;damage=0.0;hurt(12);if page!=6 || health!=0{finish(76);}
    startGame(false);
    if page!=0 || health!=100 || ammo!=36 || bossHP!=60 || phase!=1{finish(77);}
    bossHP=1;explodeAt(0.0,1.0,0.0,true);if page!=7{finish(78);}
    puts(cs("PASS defeat, restart and victory\0"));
    gamePath=cs("build/roundtrip.sav\0");configPath=cs("build/roundtrip.cfg\0");
    bench=0;startGame(false);reserve=17;health=56;bossHP=36;actors[0].x=4.2;actors[0].z=8.0;pickupTimer[2]=6.0;
    saveGame();active=false;reserve=0;resetBoss();
    let file=fopen(gamePath,cs("rb\0"));if file==0{finish(79);}
    if fread(unsafe_c_bits(unsafe_c_address<c_ptr<f64>>(checkpoint[0])) as i64,8,114,file)!=114{finish(80);}fclose(file);
    bench=1;startGame(true);
    if reserve!=17 || health!=56 || bossHP!=36 || actors[0].x!=4.2 || actors[0].z!=8.0 || pickupTimer[2]!=6.0{finish(81);}
    puts(cs("PASS checkpoint preserves boss, supplies and reserve\0"));
}
extern fn atan2(y:f64,x:f64)->f64;
// Exercise the full fight using the same movement, collision and reload logic.
fn fightSequence(){
    bossOnly=true;bench=1;settings[16]=25;settings[17]=39;settings[18]=38;settings[19]=40;settings[20]=65;settings[21]=37;
    startGame(false);
    var i:i64=0;
    while i<2500 && page==0{matchTime+=0.008;combat(0.008);i+=1;}
    if page!=6 || health!=0{finish(82);}
    puts(cs("PASS stationary player defeated by live attacks\0"));
    startGame(false);
    var dodged:bool=false;var loaded:bool=false;i=0;
    while i<3200 && page==0{
        let dx=actors[0].x-eyeX;let dz=actors[0].z-eyeZ;
        yaw=atan2(dx,dz);pitch=atan2(actors[0].y-eyeY,sqrt(dx*dx+dz*dz));
        trigger=true;
        keys[39]=state==3;
        keys[40]=state==1 && action<0.24 && eyeX<0.75;
        keys[38]=state==0 && eyeX>0.15;
        if state==2 && damage<=0.0{dodged=true;}
        if reserve==0{loaded=true;}
        matchTime+=0.008;combat(0.008);i+=1;
    }
    logNum("Fight hits %ld\n\0",hits);logNum("Fight health %ld\n\0",health);logNum("Fight attacks %ld\n\0",attackCount);
    if page!=7 || hits!=60 || !loaded || !dodged || phase!=3 || health<=0{finish(83);}
    puts(cs("PASS live victory with dodges and reload through all phases\0"));
}
