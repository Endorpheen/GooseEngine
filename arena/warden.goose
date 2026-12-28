var phase:i64=1;
var state:i64=0;
var alert:bool=false;
var action:f64=0.0;
var recovery:f64=1.6;
var lockedX:f64=0.0;var lockedY:f64=0.0;var lockedZ:f64=0.0;
var lastX:f64=0.0;var lastZ:f64=0.0;
var memory:f64=0.0;
var aiTick:f64=0.0;
var targetCell:i64=0;
var visible:bool=false;
var armSpan:f64=1.0;
var bossFloor:f64=0.3;
var attackCount:i64=0;
var hurtCount:i64=0;
var reserve:i64=36;
var pickupTimer:f64[12];
var picked:f64=0.0;
var pickedKind:i64=0;
var eyePosX:f64[2];var eyePosY:f64[2];var eyePosZ:f64[2];
var beamX:f64[2];var beamY:f64[2];var beamZ:f64[2];

fn resetBoss(){
    landingCount=0;
    poseClock= -1.0;sparkTime= -1.0;
    var anchor:i64=0;while anchor<29{fireAnchors[anchor].ready=false;anchor+=1;}
    actors[0].x=0.0;actors[0].y=1.38;actors[0].z=0.0;
    rotC=1.0;rotS=0.0;phase=1;state=0;action=0.0;recovery=1.6;alert=false;
    memory=0.0;aiTick=0.0;armSpan=1.0;bossFloor=0.3;attackCount=0;hurtCount=0;
    reserve=36;picked=0.0;blastTime=0.0;
    var i:i64=0;while i<12{pickupTimer[i]=0.0;i+=1;}
}
fn hurt(amount:i64){
    if damage>0.0 || page!=0{return;}
    var absorbed=(amount*2)/3;if absorbed>armor{absorbed=armor;}
    armor-=absorbed;armorBlocks+=absorbed;health-=amount-absorbed;damage=0.48;hurtCount+=1;
    if owns(1) && health>0 && amount-absorbed>2{health+=2;}
    if owns(7){damage=0.72;}
    soundAt(10,eyeX,eyeY,eyeZ,1.3);
    if health<=0 {health=0;outcome(false);}
}
fn eyes(time:f64){
    let x=actors[0].x;let z=actors[0].z;
    var i:i64=0;
    while i<2 {
        let side=(i as f64)*2.0-1.0;
        let u= -0.566+side*0.218;let v= -1.011-side*0.072;
        eyePosX[i]=x+rotC*u-rotS*v;eyePosZ[i]=z+rotS*u+rotC*v;
        eyePosY[i]=actors[0].y+1.854+sin(time*3.1)*0.056;i+=1;
    }
}
fn lockAim(){
    lockedX=eyeX;lockedY=eyeY-0.44;lockedZ=eyeZ;
}
fn rayAttack(deal:bool){
    var i:i64=0;
    while i<2{
        let x=eyePosX[i];let y=eyePosY[i];let z=eyePosZ[i];
        let dx=lockedX-x;let dy=lockedY-y;let dz=lockedZ-z;
        let len=sqrt(dx*dx+dy*dy+dz*dz+0.00001);
        let k=64.0/len;
        let end=cast(x,y,z,dx*k,dy*k,dz*k,0.027)*k;
        beamX[i]=x+dx*end;beamY[i]=y+dy*end;beamZ[i]=z+dz*end;
        let near=clamp(((eyeX-x)*dx+(eyeZ-z)*dz)/(dx*dx+dz*dz+0.00001),0.0,end);
        let ax=x+dx*near-eyeX;let az=z+dz*near-eyeZ;let hitY=y+dy*near;
        if deal && ax*ax+az*az<0.215 && hitY>feet-0.05 && hitY<eyeY+0.19 && near<end{
            hurt(21+phase*6);
        }
        i+=1;
    }
}
fn bossTick(dt:f64){
    let x=actors[0].x;let z=actors[0].z;let y=actors[0].y;
    let dx=eyeX-x;let dz=eyeZ-z;let range=sqrt(dx*dx+dz*dz+0.0001);
    var next:i64=1;if bossHP<=40{next=2;}if bossHP<=20{next=3;}
    if phase!=next{phase=next;soundAt(8,x,y,z,3.8);recovery=minf(recovery,0.46);}
    aiTick-=dt;memory-=dt;recovery-=dt;action-=dt;
    if aiTick<=0.0{
        aiTick=0.085;
        visible=range<34.0 && cast(x,y+0.54,z,dx,eyeY-y-0.54,dz,0.055)>=1.0;
        if visible || actors[0].life>0.16{
            if !alert{soundAt(8,x,y,z,2.4);}
            memory=7.0;lastX=eyeX;lastZ=eyeZ;alert=true;
        }
        if memory<=0.0{alert=false;}
        if alert{findRoute(lastX,lastZ);targetCell=waypoint(cell(x,z));}
        let left=cast(x,y+0.51,z,rotC*4.0,0.0,rotS*4.0,0.14);
        let right=cast(x,y+0.51,z,-rotC*4.0,0.0,-rotS*4.0,0.14);
        armSpan=clamp(minf(left,right),0.23,1.0);
    }
    if alert && state==0{
        var tx=gridX(targetCell)-x;var tz=gridZ(targetCell)-z;
        if visible && range<2.8{tx=dx;tz=dz;}
        let dist=sqrt(tx*tx+tz*tz+0.00001);
        let speed=dt*(1.55+0.67*(phase as f64));
        if (!visible || range>2.23) && dist>0.056 && (attackCount>0 || !visible || range>9.0) {
            let ratio=minf(1.0,speed/dist);
            let nx=x+ratio*tx;let nz=z+ratio*tz;
            if !blocked[..][cell(nx,nz)] {actors[0].x=nx;actors[0].z=nz;}
        }
        if visible{
            // The bill points slightly left in model space.
            let c=(0.91*(-dz)-0.414*dx)/range;
            let s=(0.91*dx-0.414*dz)/range;
            let d=rotC*s-rotS*c;
            var step=clamp(d*8.0,-4.8,4.8);
            if rotC*c+rotS*s< -0.76 {step=4.8;}
            let angle=step*dt;
            let a=rotC*cos(angle)-rotS*sin(angle);
            rotS=rotS*cos(angle)+rotC*sin(angle);rotC=a;
            if recovery<=0.0 && rotC*c+rotS*s>0.926{
                lockAim();attackCount+=1;
                if range<2.64 && absf(y-eyeY)<1.9{state=3;action=0.52;}
                else {state=1;action=1.16-0.14*(phase as f64);}
                soundAt(12,x,y+1.8,z,1.72);
            }
        }
    }
    let level=altitude[..][cell(actors[0].x,actors[0].z)];
    bossFloor+=clamp(level-bossFloor,-4.9*dt,5.7*dt);
    actors[0].y=1.08+bossFloor+0.054*sin(matchTime*6.2)+maxf(0.0,actors[0].life)*0.47;
    if state==3{actors[0].y+=0.28*sin(action*6.0);}
    eyes(matchTime);
    if state==1{
        rayAttack(false);
        if action<=0.0 {state=2;action=0.29;soundAt(13,x,y,z,2.6);}
    }else if state==2{
        rayAttack(true);
        if action<=0.0{state=0;recovery=1.54-0.28*(phase as f64);}
    }else if state==3 && action<=0.0{
        if range<3.13 && absf(y-eyeY)<1.97 && cast(x,y,z,dx,eyeY-y,dz,0.07)>=1.0 {hurt(27+phase*5);}
        soundAt(2,x,y,z,2.6);state=4;action=0.28;
    }else if state==4 && action<=0.0{state=0;recovery=1.19-0.16*(phase as f64);}
}
fn supplyX(i:i64)->f64{
    var x:f64=5.16;
    if i>=4{x=14.16;}if i>=8{x=26.2;}
    if i%2==0{return -x;}return x;
}
fn supplyZ(i:i64)->f64{
    if i%4<2{return -7.76;}return 7.76;
}
fn supplyY(i:i64)->f64{if i>=8{return 3.6;}return 0.0;}
fn isHealth(i:i64)->bool{return (i+i/2+i/4)%2==0;}
fn service(dt:f64){
    picked-=dt;var i:i64=0;
    while i<12{
        pickupTimer[i]-=dt;
        if pickupTimer[i]<=0.0 && absf(eyeX-supplyX(i))<0.92 && absf(eyeZ-supplyZ(i))<0.92 && absf(feet-supplyY(i))<1.46{
            let med=isHealth(i);
            if (med && health<100) || (!med && reserve<maxStock(equipped)){
                if med {health+=38;if health>100{health=100;}pickedKind=1;}
                else {addAmmo(equipped,refillCount(equipped));pickedKind=2;}
                pickupTimer[i]=12.0;picked=1.5;soundAt(14,eyeX,eyeY,eyeZ,0.78);
            }
        }
        i+=1;
    }
}
fn supplies(t:f64){
    var i:i64=0;
    while i<12{
        if pickupTimer[i]<=0.0{
            let x=supplyX(i);let z=supplyZ(i);let floorY=supplyY(i);let y=floorY+0.59+0.11*sin(t*3.4+(i as f64));
            if dockPanels{
                var signal:i64=7;if isHealth(i){signal=6;}
                dockSignal(joint(x,floorY,z),0.89,0.89,0.101,signal);
            }else{iron();box(x,floorY+0.04,z,0.89,0.08,0.89);}
            if isHealth(i){material(0.13,2.1,1.58,0.01);}else{gold();}
            if !dockPanels{box(x,floorY+0.09,z,0.71,0.026,0.71);}
            if isHealth(i){
                box(x,y,z,0.52,0.15,0.15);box(x,y,z,0.15,0.52,0.15);box(x,y,z,0.15,0.15,0.52);
            }else{
                var k:i64= -1;
                while k<=1{
                    let u=x+0.166*(k as f64);
                    steel();box(u,y,z,0.138,0.46,0.18);gold();box(u,y+0.106,z,0.142,0.16,0.189);k+=1;
                }
            }
        }
        i+=1;
    }
}
fn beam(x:f64,y:f64,z:f64,a:f64,b:f64,c:f64,size:f64){
    let dx=a-x;let dy=b-y;let dz=c-z;let inv=size/sqrt(dx*dx+dz*dz+0.0001);
    let u=dz*inv;let v= -dx*inv;
    face(x-u,y,z-v,dx,dy,dz,2.0*u,0.0,2.0*v,1.0);
    face(x,y-size,z,dx,dy,dz,0.0,2.0*size,0.0,1.0);
}
fn attacks(t:f64){
    if state==1 || state==2{
        var i:i64=0;
        while i<2{
            var x=eyePosX[i];var y=eyePosY[i];var z=eyePosZ[i];
            if skinReady{
                let sign=(i as f64)*2.0-1.0;
                let socket=transformed(transforms[..][7],joint(-0.566+sign*0.218,1.854,-1.011-sign*0.072));
                x=socket.x;y=socket.y;z=socket.z;
            }
            let a=beamX[i];let b=beamY[i];let c=beamZ[i];
            var r:f64=0.004;
            if state==2{r=0.039+0.014*sin(t*47.0);material(4.0,0.88,0.13,0.0);}
            else{material(2.1,0.09,0.018,0.0);}
            beam(x,y,z,a,b,c,r);
            let flare=0.048+0.047*absf(sin(t*13.0));
            oval(x,y,z,flare,flare,flare,0.0,0.0,7);
            if state==2{gold();oval(a,b,c,0.27,0.27,0.27,0.0,0.0,7);}
            i+=1;
        }
    }
    if state==3 || state==4 {
        var i:i64=0;
        let r=3.12;let y=bossFloor+0.15+0.054*sin(t*19.0);
        while i<42{
            let a=(i as f64)*0.14959965;
            ember();if state==4{gold();}
            beam(actors[0].x+r*cos(a),y,actors[0].z+r*sin(a),actors[0].x+r*cos(a+0.123),y,actors[0].z+r*sin(a+0.123),0.041);
            i+=1;
        }
    }
}
