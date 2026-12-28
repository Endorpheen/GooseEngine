var blastTime:f64=0.0;
var blastX:f64=0.0;
var blastY:f64=0.0;
var blastZ:f64=0.0;
fn explodeAt(x:f64,y:f64,z:f64,hit:bool){
    blastX=x;blastY=y;blastZ=z;blastTime=0.37;
    soundAt(2,x,y,z,1.3);
    if hit{
        soundAt(10,x,y,z,1.5);bossHP-=attackDamage;if owns(5){bossHP-=1;}
        if bossHP<=0 {bossHP=0;outcome(true);}
    }
}
fn combat(dt:f64){
    switchTime-=dt;moveLifts(dt);
    let before=grounded;
    let prevX=eyeX;let prevZ=eyeZ;let oldFeet=feet;
    let forward=axis(settings[16],settings[17]);let right=axis(settings[19],settings[18]);
    movePlayer(dt,forward,right,keys[settings[20]]);
    waterTick(dt,prevX,prevZ,oldFeet);visitorTick(dt);herdStep(dt);
    if eyeZ>60.0 && groundShock>0.0{
        let dx=impactX-eyeX;let dz=impactZ-eyeZ;
        eyeY+=groundShock*0.089*sin(57.0*matchTime)/(1.0+0.006*(dx*dx+dz*dz));
    }
    let dx=eyeX-actors[0].x;let dz=eyeZ-actors[0].z;
    if bossLive && dx*dx+dz*dz<1.6 && absf(eyeY-actors[0].y)<1.9{eyeX=prevX;eyeZ=prevZ;}
    if before && !grounded && vy>0.0 {soundAt(5,eyeX,feet,eyeZ,0.96);}
    if !before && grounded{soundAt(6,eyeX,feet,eyeZ,0.95);}
    stepTimer-=dt;
    if grounded && (forward!=0.0 || right!=0.0) && stepTimer<0.0{
        var k:i64=3;if absf(eyeX)>2.55 || feet>0.05{k=4;}
        soundAt(k,eyeX,feet,eyeZ,0.75);stepTimer=0.32;
    }
    blastTime-=dt;damage-=dt;
    if reloadTime>0.0{reloadTime-=dt;if owns(6){reloadTime-=0.5*dt;}if reloadTime<=0.0{var rounds=capacity(equipped)-ammo;if reserve<rounds{rounds=reserve;}ammo+=rounds;reserve-=rounds;}}
    let fire=switchTime<=0.0 && (trigger || pressed || keys[settings[21]]) && ammo>0 && reloadTime<=0.0;
    updateActors(dt,fire);pressed=false;if page==7 || film!=0{return;}
    if ammo==0 && reserve>0 && reloadTime<=0.0{reloadTime=1.1;}
    service(dt);armorTick(dt);rackTick(dt);encounterTick(dt);
    if (eyeZ<60.0 && feet< -0.22 && !overWater(eyeX,eyeZ)) || (feet<0.086 && eyeZ>39.82 && eyeZ<41.7 && absf(eyeX)<9.0){hurt(11);}
}
fn weapon(t:f64){
    let kick=clamp(cooldown/intervalFor(equipped),0.0,1.0);
    let load=sin(clamp(reloadTime/1.1,0.0,1.0)*3.14159265);
    localMesh=true;
    viewRoll=0.51*load-0.094*kick*kick+0.012*sin(t*2.42);rollC=cos(viewRoll);rollS=sin(viewRoll);
    syaw=sin(yaw);cyaw=cos(yaw);spitch=sin(pitch);cpitch=cos(pitch);
    localX=0.357+load*0.047+0.006*sin(t*2.7);localY= -0.361+0.006*sin(t*3.2)-0.25*load+kick*kick*0.032;
    localZ=0.074-(0.061+0.022*(equipped as f64))*kick*kick+load*0.042;
    localY-=maxf(0.0,switchTime)*1.14;
    drawGun(equipped,t,kick);gunFurniture(equipped,t,kick);
    if equipped==4 && kick>0.38{weaponLight(4);sleeve(0.0,0.0,1.07,0.131,0.009,0.79*kick,12);}
    if kick>0.63 && equipped==1{
        weaponLight(1);sleeve(-0.09,0.043,1.051,0.078,0.001,0.41*kick,8);sleeve(0.09,0.043,1.051,0.078,0.001,0.41*kick,8);
    }else if kick>0.63{
        let flash=(kick-0.63)*0.48;
        weaponLight(equipped);
        sleeve(0.0,0.0,0.986,0.068,flash,0.11,9);
        sleeve(0.0,0.0,1.096,flash,0.002,0.54,9);
    }
    localMesh=false;
}
fn detonation(t:f64){
    var power:f64=0.0;var x:f64=0.0;var y:f64=0.0;var z:f64=0.0;
    if cooldown>intervalFor(equipped)*0.46{
        x=eyeX+sin(yaw);y=eyeY-0.1;z=eyeZ+cos(yaw);power=clamp(cooldown/intervalFor(equipped)-0.46,0.0,0.54)*2.1;
    }
    if blastTime>0.0{
        power=blastTime*4.5;x=blastX;y=blastY;z=blastZ;
        let f=1.0-blastTime/0.37;
        var i:i64=0;
        while i<39{
            let k=i as f64;let a=k*2.39996;let r=f*(0.39+noise(k,3.0)*1.32);
            let u=x+cos(a)*r;let b=y+r*(noise(k,1.0)*2.0-0.75)-f*f*0.49;let v=z+sin(a)*r;
            let size=0.14*blastTime;
            if i%3==0{material(2.5,0.79,0.09,0.0);}else{material(0.49,2.1,3.5,0.0);}
            meshTriangle(u-size,b,v,u+size,b+size,v+size,u+cos(a)*0.13,b+size*3.0,v+sin(a)*0.13);
            i+=1;
        }
    }
    if !bossLive && waveNo==4{power=2.2*(2.5-entryTime);x=wardenX;y=bossFloor+1.6;z=wardenZ;}
    if state==2{power=2.3;x=eyePosX[1];y=eyePosY[1];z=eyePosZ[1];}
    floatAt(matrix+96,x);floatAt(matrix+100,y);floatAt(matrix+104,z);floatAt(matrix+108,power);
    if page==0 && speaker<0 && inspectPass!=10{weapon(t);}
}
// Closed cross sections. Every band starts exactly on the previous rim.
fn receiver(){
    let flat=0.9238795325;
    steel();sleeve(0.0,0.0,0.241,0.0,0.157,0.009,8);
    material(0.285,0.335,0.414,0.34);
    sleeve(0.0,0.0,0.25,0.157,0.157,0.274,8);
    bronze();sleeve(0.0,0.0,0.524,0.157,0.135,0.029,8);
    var i:i64=0;
    while i<6{
        let z=0.553+(i as f64)*0.064;
        let r=0.135-0.007*(i as f64);
        material(0.34,0.41,0.49,0.26);
        sleeve(0.0,0.0,z,r,r,0.027,8);
        iron();sleeve(0.0,0.0,z+0.027,r,r-0.017,0.011,8);
        material(0.059,0.89,1.58,0.0);sleeve(0.0,0.0,z+0.038,r-0.017,r-0.017,0.015,8);
        steel();sleeve(0.0,0.0,z+0.053,r-0.017,r-0.007,0.011,8);
        i+=1;
    }
    iron();sleeve(0.0,0.0,0.937,0.093,0.093,0.049,8);
    bronze();sleeve(0.0,0.0,0.986,0.093,0.051,0.0,8);
    let top=flat*0.157;
    iron();box(0.0,top+0.006,0.391,0.108,0.012,0.223);
    i=0;
    while i<9 {
        if i*4<ammo{material(0.07,0.98,1.62,0.02);}else{material(0.18,0.096,0.06,0.05);}
        box(0.0,top+0.014,0.303+(i as f64)*0.022,0.076,0.004,0.014);i+=1;
    }
    var side:f64= -1.0;
    while side<=1.0{
        bronze();box(side*(top+0.006),0.0,0.39,0.012,0.087,0.229);
        steel();box(side*(top+0.02),0.0,0.39,0.016,0.069,0.215);
        material(0.068,0.89,1.68,0.0);box(side*(top+0.031),0.0,0.39,0.006,0.013,0.185);
        iron();box(side*0.041,top+0.041,0.496,0.016,0.058,0.01);
        material(0.07,0.96,1.6,0.0);box(side*0.041,top+0.059,0.489,0.009,0.009,0.004);
        side+=2.0;
    }
}
var nextActor:i64=1;
var cooldown:f64=0.0;
var hits:i64=0;
fn updateActors(dt:f64,fire:bool){
    var projectiles=actors[..];
    cooldown-=dt;
    if fire && cooldown<=0.0 {shoot();}
    actors[0].life-=dt;
    var i:i64=1;
    while i<64 {
        if page==7 || film!=0{return;}
        if projectiles[i].life>0.0 {
            let id=shotType[..][i];attackDamage=powerOf(id);
            actors[i].life=projectiles[i].life-dt;
            actors[i].x=projectiles[i].x+dt*projectiles[i].vx;actors[i].y=projectiles[i].y+dt*projectiles[i].vy;actors[i].z=projectiles[i].z+dt*projectiles[i].vz;
            let x=projectiles[i].x;let y=projectiles[i].y;let z=projectiles[i].z;
            if overWater(x,z) && (y-reservoir.level)*(y-dt*projectiles[i].vy-reservoir.level)<0.0{disturb(x,z,0.15);soundAt(23,x,y,z,0.63);}
            let ax=x-actors[0].x;let b=y-actors[0].y;let az=z-actors[0].z;
            let a=ax*rotC+az*rotS;let c=az*rotC-ax*rotS;
            if wall(x,y,z,0.06,0.06) || cast(x,y,z,-dt*projectiles[i].vx,-dt*projectiles[i].vy,-dt*projectiles[i].vz,0.05)<1.0 {actors[i].life=0.0;splash(x-dt*projectiles[i].vx,y-dt*projectiles[i].vy,z-dt*projectiles[i].vz,-1,id);explodeAt(x,y,z,false);}
            else if !bossLive{
                let enemy=nearestHunter(x,y,z,0.58);
                if enemy>=0{actors[i].life=0.0;strikeHunter(enemy,attackDamage);splash(x,y,z,enemy,id);explodeAt(x,y,z,false);}
            }
            else if a*a+b*b+c*c<1.38 || (absf(a+0.43)<0.49 && b>0.0 && b<2.22 && absf(c+0.46)<0.55){
                actors[i].life=0.0;actors[0].life=0.32;hits+=1;splash(x,y,z,-2,id);explodeAt(x,y,z,true);
            }
        }
        i+=1;
    }
}
