fn testArsenal(){
    bossOnly=true;bench=1;startGame(false);
    selectWeapon(4);if equipped!=0{finish(111);}
    var i:i64=0;
    while i<4{
        eyeX=rackX(i);eyeZ=rackZ(i);feet=rackY(i);eyeY=feet+1.72;
        rackTick(0.008);
        if equipped!=i+1 || !unlocked[..][i+1] || ammo!=capacity(i+1){finish(112);}
        i+=1;
    }
    puts(cs("PASS locked slots and four world weapon pickups\0"));
    wheel(1);if equipped!=0{finish(113);}
    var last:i64=0;i=0;
    while i<5{
        selectWeapon(i);let before=ammo;let previous=nextActor;
        shoot();
        if ammo!=before-1 || shotType[..][previous]!=i || absf(cooldown-intervalFor(i))>0.0001{finish(114);}
        let count=nextActor-previous;
        if (i==1 && count!=7) || (i!=1 && count!=1){finish(115);}
        last=previous;i+=1;
    }
    wheel(1);if equipped!=0 || ammo!=35 || shotType[..][last]!=4{finish(116);}
    wheel(-1);if equipped!=4 || ammo!=1 || reserve!=1{finish(117);}
    puts(cs("PASS magazine isolation, fire modes, switching and launch identity\0"));
    gamePath=cs("build/fourth-arsenal.sav\0");armor=38;
    bench=0;saveGame();bench=1;active=false;
    resetArsenal();let file=fopen(gamePath,cs("rb\0"));
    if file==0{finish(118);}
    if fread(unsafe_c_bits(unsafe_c_address<c_ptr<f64>>(checkpoint[0])) as i64,8,114,file)!=114{finish(119);}
    fclose(file);startGame(true);
    if equipped!=4 || armor!=38 || ammo!=1 || reserve!=1 || !unlocked[..][3]{finish(120);}
    puts(cs("PASS restored inventory, armor and ammunition\0"));
    bossOnly=false;startGame(false);
    flock[0]=Hunter{x:0.0,y:1.6,z:0.0,c:1.0,s:0.0,hp:3,wait:0.0,dive:0.0,cry:0.0,flash:0.0,tx:0.0,tz:0.0};flock[1]=Hunter{x:1.5,y:1.6,z:0.0,c:1.0,s:0.0,hp:3,wait:0.0,dive:0.0,cry:0.0,flash:0.0,tx:0.0,tz:0.0};
    let prior=total;solid(0.76,1.5,0.0,0.1,3.0,2.4);
    splash(0.0,1.6,-0.36,-1,3);
    if flock[..][0].hp>0 || flock[..][1].hp!=3{finish(121);}
    total=prior;splash(0.0,1.6,-0.36,-1,4);
    if killed!=2{finish(122);}
    puts(cs("PASS splash damage, cover and no duplicate kills\0"));
}
