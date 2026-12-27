// Fixed wave sizes and a shared reverse navigation field.
struct Hunter {x:f64,y:f64,z:f64,c:f64,s:f64,hp:i64,wait:f64,dive:f64,cry:f64,flash:f64,tx:f64,tz:f64}
var flock:Hunter[5];
var waveNo:i64=1;
var killed:i64=0;
var spawned:i64=0;
var waveDelay:f64=0.0;
var flightTick:f64=0.0;
var entryTime:f64=0.0;
var bossOnly:bool=false;
var bossLive:bool=true;
var smallHit:f64=0.0;
var wardenX:f64=0.0;var wardenZ:f64=0.0;
var squeaks:i64=0;
var bites:i64=0;
var spawnPeriod:f64=0.68;
fn clearFlock(){
    waveNo=1;killed=0;spawned=0;waveDelay=0.06;flightTick=0.0;entryTime=0.0;
    bossLive=bossOnly;smallHit=0.0;bites=0;squeaks=0;
    var i:i64=0;while i<5{flock[i].hp=0;i+=1;}
}
fn survivors()->i64{
    var i:i64=0;var count:i64=0;
    while i<5{if flock[..][i].hp>0{count+=1;}i+=1;}
    return count;
}
fn spawnCell(index:i64)->i64{
    var trial:i64=0;
    while trial<36{
        var a=yaw+2.399963*(trial as f64);
        if index%2!=0{a+=0.85+0.34*(index as f64);}else if index>0{a-=0.74+0.17*(index as f64);}
        let r=6.4+((index+trial)%5) as f64;
        let x=eyeX+sin(a)*r;let z=eyeZ+cos(a)*r;
        let q=cell(x,z);
        if ((absf(x)<28.0 && absf(z)<41.8) || (eyeX>29.0 && x>31.0 && x<99.0 && absf(z)<19.0)) && !blocked[..][q] && route[..][q]>=0{
            if trial>10 || index!=0 || cast(eyeX,eyeY,eyeZ,x-eyeX,altitude[..][q]+1.5-eyeY,z-eyeZ,0.12)>=1.0{return q;}
        }
        trial+=1;
    }
    return cell(0.0,0.0);
}
fn spawnHunter(i:i64){
    let q=spawnCell(i);let x=gridX(q);let z=gridZ(q);let y=altitude[..][q]+1.6;
    flock[i]=Hunter{x:x,y:y,z:z,c:cos(yaw),s: -sin(yaw),hp:2+waveNo/3,wait:0.6,dive:0.0,cry:2.4+0.26*(i as f64),flash:0.0,tx:x,tz:z};
    soundAt(15,x,y,z,1.3);squeaks+=1;
}
fn beginArrival(){
    waveNo=4;entryTime=2.4;
    let q=spawnCell(0);wardenX=gridX(q);wardenZ=gridZ(q);
    bossFloor=altitude[..][q];actors[0].x=wardenX;actors[0].z=wardenZ;
    actors[0].y=bossFloor+5.25;rotC=cos(yaw);rotS= -sin(yaw);
    soundAt(8,wardenX,bossFloor+2.0,wardenZ,3.8);soundAt(2,wardenX,bossFloor,wardenZ,2.1);
    addAmmo(0,36);
}
fn strikeHunter(i:i64,power:i64){
    let h=flock[..][i];if h.hp<=0{return;}
    smallHit=0.14;flock[i].flash=0.12;flock[i].hp=h.hp-power;
    if h.hp<=power{
        killed+=1;soundAt(16,h.x,h.y,h.z,1.26);
        if killed==12{beginArrival();}
    }else{soundAt(15,h.x,h.y,h.z,0.53);}
}
fn nearestHunter(x:f64,y:f64,z:f64,r:f64)->i64{
    var i:i64=0;var best:i64= -1;var limit=r*r;
    while i<5{
        let h=flock[..][i];
        if h.hp>0{
            let dx=h.x-x;let dy=h.y-y;let dz=h.z-z;
            let d=dx*dx+dy*dy+dz*dz;
            if d<limit{limit=d;best=i;}
        }
        i+=1;
    }
    return best;
}
fn flight(i:i64,dt:f64,repath:bool){
    var h=flock[..][i];
    if h.hp<=0{return;}
    h.wait-=dt;h.cry-=dt;h.flash-=dt;
    let dx=eyeX-h.x;let dz=eyeZ-h.z;let range=sqrt(dx*dx+dz*dz+0.00001);
    let at=cell(h.x,h.z);
    if repath{
        let q=waypoint(at);
        h.tx=gridX(q);h.tz=gridZ(q);
        if range<4.2 && cast(h.x,h.y,h.z,dx,eyeY-h.y,dz,0.25)>=1.0{h.tx=eyeX;h.tz=eyeZ;}
    }
    if h.cry<0.0{soundAt(15,h.x,h.y,h.z,0.68);h.cry=2.65+0.13*(i as f64);squeaks+=1;}
    let desired=altitude[..][at]+1.51+0.21*sin(matchTime*4.8+(i as f64));
    let closer=range<2.1 && cast(h.x,h.y,h.z,dx,eyeY-h.y,dz,0.12)>=1.0;
    var target=desired;
    if closer{target=eyeY-0.16;}
    h.y+=clamp(target-h.y,-4.5*dt,4.5*dt);
    if h.dive>0.0{
        h.dive-=dt;
        if h.dive<=0.0{
            if closer && range<1.78 && absf(h.y-eyeY)<1.17{hurt(5+waveNo*2);bites+=1;}
            h.wait=1.38+0.13*(i as f64);soundAt(7,h.x,h.y,h.z,1.6);
        }
    }else if closer && h.wait<=0.0 && range<1.43{
        h.dive=0.35;soundAt(15,h.x,h.y,h.z,1.15);squeaks+=1;
    }
    var vx=h.tx-h.x;var vz=h.tz-h.z;
    let normV=sqrt(vx*vx+vz*vz+0.0001);
    vx/=normV;vz/=normV;
    if closer{h.s=dx/range;h.c= -dz/range;}
    else{h.s=vx;h.c= -vz;}
    if closer && range<1.13{vx=0.0;vz=0.0;}
    var j:i64=0;
    while j<5{
        if j!=i && flock[..][j].hp>0{
            let ax=h.x-flock[..][j].x;let az=h.z-flock[..][j].z;
            let r2=ax*ax+az*az;
            if r2<1.3{vx+=ax*(1.3-r2)*1.3;vz+=az*(1.3-r2)*1.3;}
        }
        j+=1;
    }
    let step=dt*(2.15+0.43*(waveNo as f64)+0.23*sin(matchTime*2.7+(i as f64)));
    let nx=h.x+vx*step;let nz=h.z+vz*step;
    if !blocked[..][cell(nx,h.z)] && !wall(nx,h.y-0.29,h.z,0.29,0.58){h.x=nx;}
    if !blocked[..][cell(h.x,nz)] && !wall(h.x,h.y-0.29,nz,0.29,0.58){h.z=nz;}
    flock[i]=h;
}
fn encounterTick(dt:f64){
    if waveNo==0 && !bossLive{enterFinal();if waveNo==0{return;}}
    smallHit-=dt;
    if bossLive{bossTick(dt);return;}
    if waveNo==4{
        entryTime-=dt;
        actors[0].y=1.08+bossFloor+4.0*clamp(entryTime-0.5,0.0,1.0);
        if entryTime<=0.0{
            bossLive=true;alert=true;memory=18.0;lastX=eyeX;lastZ=eyeZ;aiTick=0.0;recovery=1.1;
            soundAt(2,wardenX,bossFloor,wardenZ,3.4);
        }
        return;
    }
    flightTick-=dt;waveDelay-=dt;
    let tick=flightTick<=0.0;
    if tick{findRoute(eyeX,eyeZ);flightTick=0.115;}
    if spawned<waveNo+2 && waveDelay<=0.0{
        spawnHunter(spawned);spawned+=1;waveDelay=spawnPeriod-0.09*(waveNo as f64);
    }
    var i:i64=0;while i<spawned{flight(i,dt,tick);i+=1;}
    if spawned==waveNo+2 && survivors()==0 && waveNo<3{
        waveNo+=1;spawned=0;waveDelay=1.52;
        soundAt(14,eyeX,eyeY,eyeZ,0.87);
    }
}
fn storeFlock(){
    checkpoint[40]=waveNo as f64;checkpoint[41]=killed as f64;checkpoint[42]=spawned as f64;
    checkpoint[43]=waveDelay;checkpoint[44]=entryTime;checkpoint[45]=0.0;if bossLive{checkpoint[45]=1.0;}
    var i:i64=0;while i<5{
        let h=flock[..][i];let j=46+6*i;
        checkpoint[j]=h.x;checkpoint[j+1]=h.y;checkpoint[j+2]=h.z;checkpoint[j+3]=h.hp as f64;checkpoint[j+4]=h.wait;checkpoint[j+5]=h.cry;
        i+=1;
    }
}
fn restoreFlock(){
    waveNo=checkpoint[40] as i64;killed=checkpoint[41] as i64;spawned=checkpoint[42] as i64;
    waveDelay=checkpoint[43];entryTime=checkpoint[44];bossLive=checkpoint[45]==1.0;
    wardenX=actors[0].x;wardenZ=actors[0].z;
    var i:i64=0;while i<5{
        let j=46+6*i;
        flock[i]=Hunter{x:checkpoint[j],y:checkpoint[j+1],z:checkpoint[j+2],c:1.0,s:0.0,hp:checkpoint[j+3] as i64,wait:checkpoint[j+4],dive:0.0,cry:checkpoint[j+5],flash:0.0,tx:checkpoint[j],tz:checkpoint[j+2]};
        i+=1;
    }
}
