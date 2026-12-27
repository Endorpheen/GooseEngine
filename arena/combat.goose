var blastTime:f64=0.0;
var blastX:f64=0.0;
var blastY:f64=0.0;
var blastZ:f64=0.0;
fn explodeAt(x:f64,y:f64,z:f64,hit:bool){
    blastX=x;blastY=y;blastZ=z;blastTime=0.37;
    soundAt(2,x,y,z,1.3);
    if hit{
        soundAt(10,x,y,z,1.5);bossHP-=1;
        if bossHP<=0 {bossHP=0;active=false;showPage(7);}
    }
}
fn combat(dt:f64){
    let before=grounded;
    let forward=axis(settings[16],settings[17]);let right=axis(settings[19],settings[18]);
    movePlayer(dt,forward,right,keys[settings[20]]);
    if before && !grounded && vy>0.0 {soundAt(5,eyeX,feet,eyeZ,0.96);}
    if !before && grounded{soundAt(6,eyeX,feet,eyeZ,0.95);}
    stepTimer-=dt;
    if grounded && (forward!=0.0 || right!=0.0) && stepTimer<0.0{
        var k:i64=3;if absf(eyeX)>2.55 || feet>0.05{k=4;}
        soundAt(k,eyeX,feet,eyeZ,0.75);stepTimer=0.32;
    }
    blastTime-=dt;damage-=dt;
    if reloadTime>0.0{reloadTime-=dt;if reloadTime<=0.0{ammo=36;}}
    let fire=(trigger || pressed || keys[settings[21]]) && ammo>0 && reloadTime<=0.0;
    updateActors(dt,fire);pressed=false;
    if ammo==0 && reloadTime<=0.0{reloadTime=1.1;}
    let dx=eyeX-actors[0].x;let dz=eyeZ-actors[0].z;
    if damage<=0.0 && (feet< -0.22 || dx*dx+dz*dz<1.38){
        health-=10;damage=0.69;soundAt(10,eyeX,eyeY,eyeZ,1.0);
        if health<=0{health=0;active=false;showPage(6);}
    }
}
