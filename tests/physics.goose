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
    finish(0);
}
