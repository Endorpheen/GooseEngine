struct Solid {x:f64,y:f64,z:f64,w:f64,h:f64,d:f64}
var solids:Solid[512];
var total:i64=0;
fn solid(x:f64,y:f64,z:f64,w:f64,h:f64,d:f64){
    solids[total]=Solid{x:x,y:y,z:z,w:w*0.5,h:h*0.5,d:d*0.5};
    total+=1;
}
fn solidBox(x:f64,y:f64,z:f64,w:f64,h:f64,d:f64){
    box(x,y,z,w,h,d);solid(x,y,z,w,h,d);
}
fn absf(a:f64)->f64 {if a<0.0{return -a;}return a;}
fn overlaps(i:i64,x:f64,z:f64,r:f64)->bool {
    return absf(solids[..][i].x-x)<solids[..][i].w+r && absf(solids[..][i].z-z)<solids[..][i].d+r;
}
fn wall(x:f64,y:f64,z:f64,r:f64,h:f64)->bool {
    var i:i64=0;
    while i<total{
        if overlaps(i,x,z,r) && y<solids[..][i].y+solids[..][i].h && y+h>solids[..][i].y-solids[..][i].h{return true;}
        i+=1;
    }
    return false;
}
var vy:f64=0.0;
var grounded:bool=false;
var feet:f64=0.0;
fn movePlayer(dt:f64,forward:f64,right:f64,jump:bool){
    let step=dt*5.6/maxf(1.0,sqrt(forward*forward+right*right));
    let x=eyeX+(sin(yaw)*forward+cos(yaw)*right)*step;
    let z=eyeZ+(cos(yaw)*forward-sin(yaw)*right)*step;
    if !wall(x,feet+0.29,eyeZ,0.28,1.55){eyeX=x;}
    if !wall(eyeX,feet+0.29,z,0.28,1.55){eyeZ=z;}
    if grounded && jump {vy=6.9;}
    vy-=18.0*dt;
    var level:f64=-100.0;
    var ceiling:f64=1000.0;
    var i:i64=0;
    while i<total {
        if overlaps(i,eyeX,eyeZ,0.28){
            let top=solids[..][i].y+solids[..][i].h;
            let bottom=solids[..][i].y-solids[..][i].h;
            if bottom>=feet+1.8399{ceiling=minf(ceiling,bottom-1.84);}
            if top<=feet+0.29 {level=maxf(level,top);}
        }
        i+=1;
    }
    feet+=vy*dt;
    if feet>ceiling{feet=ceiling;vy=minf(vy,0.0);}
    grounded=feet<=level;
    if grounded {feet=level;vy=0.0;}
    eyeY=feet+1.72;
}
struct Actor {x:f64,y:f64,z:f64,vx:f64,vy:f64,vz:f64,life:f64}
var actors:Actor[64];
var nextActor:i64=1;
var cooldown:f64=0.0;
var hits:i64=0;
fn shoot(){
    ammo-=1;soundAt(1,eyeX,eyeY,eyeZ,1.03);
    let i=nextActor;
    nextActor=1+nextActor%63;
    actors[i]=Actor{x:eyeX,y:eyeY,z:eyeZ,vx:sin(yaw)*cos(pitch)*23.0,vy:sin(pitch)*23.0,vz:cos(yaw)*cos(pitch)*23.0,life:2.0};
    cooldown=0.18;
}
fn updateActors(dt:f64,fire:bool){
    var projectiles=actors[..];
    cooldown-=dt;
    if fire && cooldown<=0.0 {shoot();}
    actors[0].life-=dt;
    var i:i64=1;
    while i<64 {
        if projectiles[i].life>0.0 {
            actors[i].life=projectiles[i].life-dt;
            actors[i].x=projectiles[i].x+dt*projectiles[i].vx;actors[i].y=projectiles[i].y+dt*projectiles[i].vy;actors[i].z=projectiles[i].z+dt*projectiles[i].vz;
            let x=projectiles[i].x;let y=projectiles[i].y;let z=projectiles[i].z;
            let ax=x-actors[0].x;let b=y-actors[0].y;let az=z-actors[0].z;
            let a=ax*rotC+az*rotS;let c=az*rotC-ax*rotS;
            if wall(x,y,z,0.06,0.06) || cast(x,y,z,-dt*projectiles[i].vx,-dt*projectiles[i].vy,-dt*projectiles[i].vz,0.05)<1.0 {actors[i].life=0.0;explodeAt(x,y,z,false);}
            else if a*a+b*b+c*c<1.38 || (absf(a+0.43)<0.49 && b>0.0 && b<2.22 && absf(c+0.46)<0.55){
                actors[i].life=0.0;actors[0].life=0.32;hits+=1;explodeAt(x,y,z,true);
            }
        }
        i+=1;
    }
}
