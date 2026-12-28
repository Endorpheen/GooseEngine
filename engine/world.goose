struct Solid {x:f64,y:f64,z:f64,w:f64,h:f64,d:f64}
var solids:Solid[768];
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
    if z>59.99 && woodlandCollision(x,y,z,r){return true;}
    if portalWallHit(x,y,z,r,h){return true;}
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
    driveDoors(dt);
    let water=swimColumn(eyeX,eyeZ);
    let wet=water.depth>0.45 && feet<water.level-0.45;
    var speed:f64=5.6;if wet{speed=3.24;}
    let step=dt*speed/maxf(1.0,sqrt(forward*forward+right*right));
    let vx=(sin(yaw)*forward+cos(yaw)*right)*step;let vz=(cos(yaw)*forward-sin(yaw)*right)*step;
    var moveX=vx;var moveZ=vz;
    if eyeZ>80.0 && dt>0.0{
        let grip=gripAt(eyeX,eyeZ);let response=minf(1.0,dt*22.0*grip);
        driftX+=(vx/dt-driftX)*response;driftZ+=(vz/dt-driftZ)*response;moveX=driftX*dt;moveZ=driftZ*dt;
    }else{driftX=0.0;driftZ=0.0;}
    let x=eyeX+moveX;let z=eyeZ+moveZ;
    if wet && jump && overWater(eyeX,eyeZ) && feet>reservoir.level-1.42{
        let rim=reservoir.level+0.15;
        if !wall(x,rim+0.01,z,0.28,1.84) && wall(x,rim-0.18,z,0.28,0.17){vy=maxf(vy,7.85);}
    }
    if !wall(x,feet+0.29,eyeZ,0.28,1.55){eyeX=x;}else{driftX=0.0;}
    if !wall(eyeX,feet+0.29,z,0.28,1.55){eyeZ=z;}else{driftZ=0.0;}
    if wet{
        let buoyancy=clamp((water.level-feet-1.28)*3.2,-2.1,1.92);
        var target=buoyancy+minf(0.0,sin(pitch)*forward)*5.1;
        if jump{target=6.9;}
        vy+=(target-vy)*minf(1.0,dt*6.2);
    }else{
        if grounded && jump {vy=6.9;}
        vy-=18.0*dt;
    }
    var level:f64=-100.0;
    if eyeZ>=60.0{level=groundHeight(eyeX,eyeZ);}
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
