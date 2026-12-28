// The bath attendants follow separate clocks and react to the visitor.
struct Attendant {x:f64,y:f64,z:f64,angle:f64,velocity:f64,cycle:f64,wait:f64,action:i64,serial:i64,gesture:f64,breath:f64,blink:f64,crouch:f64,tilt:f64}
var visitors:Attendant[3];
var visitorReady:bool=false;
fn resetVisitors(){
    var i:i64=0;while i<3{
        var x:f64=52.36;var z:f64= -4.1;var y:f64=0.0;var a:f64= -1.32;
        if i==1{x=54.96;z=0.28;y= -0.72;a= -1.46;}
        if i==2{x=61.81;z=12.92;a=0.19;}
        visitors[i]=Attendant{x:x,y:y,z:z,angle:a,velocity:0.0,cycle:0.0,wait:1.0+(i as f64),action:(i+2)%3,serial:0,gesture:0.0,breath:(i as f64)*1.61,blink:0.0,crouch:0.0,tilt:0.0};
        i+=1;
    }
    visitorReady=true;
}
fn visitorTick(dt:f64){
    if !visitorReady{resetVisitors();}
    if eyeX<21.0 || eyeZ>56.0{return;}
    var i:i64=0;while i<3{
        var a=visitors[..][i];let id=i as f64;
        let dx=eyeX-a.x;let dz=eyeZ-a.z;let range=sqrt(dx*dx+dz*dz);
        a.wait-=dt;a.breath+=dt*(1.87+id*0.33+0.31/(range+0.01));
        if a.wait<0.0{
            a.serial+=1;let f=noise(id+0.5*(a.serial as f64),a.x+eyeZ*0.27+eyeX);
            a.action=(f*4.99) as i64;a.wait=1.58+noise(f,a.z)*3.25;
            if range<22.0{soundAt(24,a.x,a.y+1.93,a.z,0.66+0.25*f);}
        }
        let gaze=atan2(dx,-dz);var heading=gaze;
        var target:f64=0.0;
        if i!=1 && a.action==0 && range>1.46{
            target=0.85;
            if i==0{heading=0.0;if a.z< -8.0 || (a.z< -4.0 && a.serial%2==1){heading=3.141592654;}}
            else{heading=1.570796327;if a.x>69.0 || (a.x>60.0 && a.serial%2==1){heading= -1.570796327;}}
        }
        let turn=atan2(sin(heading-a.angle),cos(heading-a.angle));
        a.angle+=clamp(turn*3.2,-2.14,2.14)*dt;
        if absf(turn)>0.48{target=0.0;}
        a.velocity+=(target-a.velocity)*dt*5.6;
        let step=a.velocity*dt;
        let u=a.x+sin(a.angle)*step;let v=a.z-cos(a.angle)*step;
        if !wall(u,a.y+0.04,v,0.29,1.95) && (i==1 || !overWater(u,v)){
            a.x=u;a.z=v;a.cycle+=step*6.28;
        }else{a.velocity=0.0;}
        var hand:f64=0.0;if a.action==1 || a.action==4{hand=1.0;}if range<1.6{hand=1.21;}
        a.gesture+=(hand-a.gesture)*dt*3.8;
        var bend:f64=0.0;var twist:f64=0.0;
        if a.action==3{bend=0.106*(1.0-cos(a.breath*2.0));}
        if a.action==2{twist=1.17*sin(a.breath*2.4);}
        a.crouch+=(bend-a.crouch)*dt*6.8;a.tilt+=(twist-a.tilt)*dt*8.6;
        a.blink=clamp((cos(a.breath*0.79)-0.994)*192.0,0.0,1.0);
        if i==1 && a.serial>0 && a.wait<=0.46 && a.wait>0.46-dt{
            disturb(a.x,a.z,0.16);soundAt(23,a.x,reservoir.level,a.z,0.73);
        }
        visitors[i]=a;i+=1;
    }
}
fn greySkin(id:i64){rigMaterial(id,0.672,0.723,0.752,-0.61);}
fn handPose(poseData:f32[:],id:i64,p:Joint,s:f64,curl:f64){
    greySkin(id);rigOval(poseData,id,p.x,p.y-0.054,p.z,0.053,0.089,0.035,s*0.007,0.12,10);
    var j:i64=0;while j<5{
        let f=(j as f64)-1.5;var x=p.x+s*0.023*f;var y=p.y-0.114;
        var length=0.139-0.015*absf(f);var spread=s*f*0.01;
        if j==4{x=p.x-s*0.04;y=p.y-0.06;length=0.093;spread= -s*0.042;}
        let a=joint(x,y,p.z);let b=joint(x+spread,y-length*0.52,p.z-0.024*curl);
        let c=joint(x+1.31*spread,y-length*(1.0-0.37*curl),p.z-0.065*curl);
        skinChain(poseData,id,Chain{root:a,hinge:b,tip:c},0.013,0.011,0.007,0.001,0.001,2,7);
        rigOval(poseData,id,c.x,c.y,c.z,0.0071,0.009,0.007,0.0,0.0,6);j+=1;
    }
}
var blinkPreview:i64= -1;
fn attendantEye(stream:f32[:],id:i64,x:f64,y:f64,z:f64,s:f64,a:Attendant,detail:i64){
    let tr=poseFrames[..][id];let dx=eyeX-tr.x;let dz=eyeZ-tr.z;
    let forward=maxf(0.26,dx*tr.s-dz*tr.c-0.157);
    let horizontal=(dx*tr.c+dz*tr.s-(x-tr.x))/forward;
    let vertical=(eyeY-y)/forward;
    let look=joint(clamp(0.58*horizontal+0.024*sin(a.breath*1.72),-0.22,0.22),clamp(0.69*vertical,-0.21,0.21),0.0);
    let patch=EyePatch{center:joint(x,y,z+0.034),width:0.084,height:0.064,depth:0.106,tilt:0.32*s,sweep:0.48*s};
    eyePatch(stream,id,patch,look,a.blink,detail,detail/2);
}
fn alienFace(poseData:f32[:],id:i64,x:f64,h:f64,z:f64,a:Attendant,detail:i64){
    let gape=0.005+0.015*a.gesture+0.009*sin(a.breath*2.7)*sin(a.breath*2.7);
    greySkin(id);cranium(poseData,id,x,h,z,gape,detail);
    lips(poseData,id,x,h,z,gape);
    greySkin(id);rigOval(poseData,id,x,h-0.083,z-0.215,0.019,0.035,0.014,0.0,0.19,12);
    var s:f64= -1.0;while s<=1.0{
        rigMaterial(id,0.12,0.094,0.132,0.1);rigOval(poseData,id,x+s*0.012,h-0.101,z-0.224,0.006,0.008,0.006,s*0.002,0.0,7);
        let ex=x+s*0.093;let ey=h+0.014;let ez=z-0.157;
        if continuousEyes{attendantEye(poseData,id,ex,ey,ez,s,a,detail);}else{
            rigMaterial(id,0.082,0.104,0.147,0.54);rigOval(poseData,id,ex,ey,ez,0.084,0.059,0.066,s*0.031,0.0,detail);
            let gaze=0.009*sin(a.breath*1.72);
            rigMaterial(id,0.11,0.237,0.254,0.47);rigOval(poseData,id,ex+gaze,ey,ez-0.061,0.033,0.036,0.01,0.0,0.0,12);
            rigMaterial(id,0.014,0.015,0.028,0.46);rigOval(poseData,id,ex+gaze,ey,ez-0.069,0.018,0.031,0.006,0.0,0.0,10);
            if a.blink<0.56{
                rigMaterial(id,1.47,1.58,1.63,0.01);rigOval(poseData,id,ex+0.012,ey+0.018,ez-0.073,0.007,0.005,0.004,0.0,0.0,7);
            }
            greySkin(id);eyelids(poseData,id,ex,ey,ez,s,a.blink);
        }
        greySkin(id);
        rigOval(poseData,id,x+s*0.177,h-0.032,z+0.008,0.019,0.057,0.033,s*0.013,0.1,10);
        s+=2.0;
    }
}
fn attendant(poseData:f32[:],a:Attendant,id:i64){
    let x=a.x;let y=a.y;let z=a.z;let t=a.breath;
    let dist=sqrt((x-eyeX)*(x-eyeX)+(z-eyeZ)*(z-eyeZ));var detail:i64=22;
    if dist<4.2{detail=32;}else if dist>13.0{detail=14;}
    poseCounts[8+id*poseStride]=0;poseFrames[id]=PoseFrame{x:x,z:z,c:cos(a.angle),s:sin(a.angle)};
    let sway=sin(a.cycle)*0.041*a.velocity+0.013*sin(t);
    let breath=0.012*sin(t);let fold=a.crouch;
    let hip=joint(x+sway,y+1.021+0.026*absf(sin(a.cycle))*a.velocity-fold,z);
    let chest=joint(x+sway*0.64,hip.y+0.538+breath,z-0.076-fold*0.71);
    let neck=joint(chest.x+sin(t)*0.026,chest.y+0.328,chest.z-0.107);
    greySkin(id);skinChain(poseData,id,Chain{root:chest,hinge:joint(chest.x,chest.y+0.153,chest.z-0.056),tip:neck},0.111,0.071,0.079,0.006,0.007,5,16);
    rigMaterial(id,0.127,0.164,0.21,0.24);
    rigOval(poseData,id,hip.x,hip.y,z,0.203,0.177,0.142,0.0,0.0,detail);
    skinChain(poseData,id,Chain{root:hip,hinge:joint(chest.x,hip.y+0.219,z-0.026),tip:chest},0.166,0.138,0.179+breath,0.008,0.024,6,18);
    rigOval(poseData,id,chest.x,chest.y-0.071,chest.z,0.267,0.189+breath,0.165,0.0,0.11,detail);
    rigMaterial(id,0.172,0.342,0.348,0.48);rigOval(poseData,id,chest.x,chest.y+0.072,chest.z-0.026,0.162,0.052,0.134,0.0,0.0,14);
    var s:f64= -1.0;while s<=1.0{
        let stride=cos(a.cycle)*s;let raise=maxf(0.0,s*sin(a.cycle));
        let root=joint(hip.x+s*0.11,hip.y,z);
        let foot=joint(x+s*0.155,y+0.095+0.143*raise*a.velocity,z+0.246*stride*a.velocity);
        let leg=solveLimb(root,foot,joint(s*0.13,0.0,-1.0),0.498,0.503);
        rigMaterial(id,0.16,0.198,0.222,0.27);
        skinChain(poseData,id,leg,0.101,0.068,0.042,0.033,0.024,6,13);
        rigOval(poseData,id,foot.x,foot.y-0.029,foot.z-0.059,0.078,0.067,0.151,0.0,0.12,12);
        let shoulder=joint(chest.x+s*0.221,chest.y-0.012,chest.z);
        var lift=a.gesture;if a.action==4 && s<0.0{lift*=0.23;}
        let reach=joint(chest.x+s*(0.321+lift*0.125+0.04*sin(t)),chest.y-0.841+lift*0.956,chest.z-0.107-stride*0.22*a.velocity-lift*0.43);
        let arm=solveLimb(shoulder,reach,joint(s*0.62,-0.71,0.96),0.426,0.454);
        greySkin(id);rigOval(poseData,id,shoulder.x,shoulder.y,shoulder.z,0.081,0.099,0.09,0.0,0.03,12);
        skinChain(poseData,id,arm,0.079,0.051,0.031,0.014,0.019,6,12);
        handPose(poseData,id,arm.tip,s,0.44+0.36*sin(t*2.65+s));
        s+=2.0;
    }
    let turn=0.161*sin(t*0.91)+a.tilt;
    let frame=poseFrames[..][id];
    let cx=x+frame.c*(neck.x-x)-frame.s*(neck.z-z);let cz=z+frame.s*(neck.x-x)+frame.c*(neck.z-z);
    poseFrames[id]=PoseFrame{x:cx,z:cz,c:cos(a.angle+turn),s:sin(a.angle+turn)};
    alienFace(poseData,id,cx,neck.y+0.12,cz,a,detail);
}
fn hollow(u:f64,v:f64)->f64{
    let b=1.0+u*u+v*v;return 1.0/(b*b);
}
// A continuous cranial surface with paired orbits, cheekbones and a moving jaw.
fn skullPoint(a:f64,p:f64,gape:f64)->Joint{
    let t=sin(p);let ring=cos(p);let x=sin(a)*ring*(0.212+0.071*t);
    let y=0.042+0.289*t;let side=absf(x);let c=cos(a);
    var z=0.034*t-c*ring*(0.192+0.023*t);
    if c>0.0{
        let orbit=(side-0.09)/0.081;let brow=(y-0.011-0.29*(side-0.09))/0.06;
        z+=c*(0.038*hollow(orbit,brow)-0.043*hollow(orbit,brow-1.11)-0.032*hollow(orbit,brow+1.23));
        z-=c*(0.035*hollow(x/0.039,(y+0.069)/0.079)+0.041*hollow(x/0.057,(y+0.138)/0.061)+0.045*hollow(x/0.082,(y+0.197)/0.069));
    }
    return joint(x,y-gape*clamp((-y-0.143)*18.0,0.0,1.0),z);
}
fn skullVertex(poseData:f32[:],id:i64,x:f64,h:f64,z:f64,p:Joint,n:Joint){
    smoothVertex(poseData,id,x+p.x,h+p.y,z+p.z,n.x,n.y,n.z);
}
fn cranium(poseData:f32[:],id:i64,x:f64,h:f64,z:f64,gape:f64,detail:i64){
    // The central difference needs three position rings. Only two
    // normal rings survive until the connecting triangles are emitted.
    if detail<2 || detail>32{finish(175);}
    var points:Joint[195];var normals:Joint[130];
    let n=detail*2;let m=detail+detail/2;
    var j:i64=0;while j<=m+1{
        let next=(j%3)*65;
        if j<=m{
            var col:i64=0;while col<=n{
                points[next+col]=skullPoint(6.283185307*(col as f64)/(n as f64),3.141592654*((j as f64)/(m as f64)-0.5),gape);
                col+=1;
            }
        }
        let row=j-1;
        j+=1;
        if row<0{continue;}
        let current=(row%3)*65;let prev=((row+2)%3)*65;
        let nowN=(row%2)*65;let oldN=65-nowN;
        let p=points[..];let v=normals[..];
        var i:i64=0;while i<=n{
            let k=current+i;
            if row==0{normals[nowN+i]=joint(0.0,-1.0,0.0);}
            else if row==m{normals[nowN+i]=joint(0.0,1.0,0.0);}
            else{
                var a=k-1;var b=k+1;if i==0{a=k+n-1;}if i==n{b=k-n+1;}
                normals[nowN+i]=unitJoint(jcross(vectorTo(p[prev+i],p[next+i]),vectorTo(p[a],p[b])));
            }
            if row>0 && i>0{
                if reuseCorners && id>=0{
                    if row>1{copyPoseVertex(poseData,id,6*n-4);copyPoseVertex(poseData,id,6*n-1);}
                    else{
                        if i==1{skullVertex(poseData,id,x,h,z,p[prev+i-1],v[oldN+i-1]);}else{copyPoseVertex(poseData,id,5);}
                        skullVertex(poseData,id,x,h,z,p[prev+i],v[oldN+i]);
                    }
                    skullVertex(poseData,id,x,h,z,p[k],v[nowN+i]);copyPoseVertex(poseData,id,1);
                    if i==1{skullVertex(poseData,id,x,h,z,p[k-1],v[nowN+i-1]);}else{copyPoseVertex(poseData,id,8);}
                    copyPoseVertex(poseData,id,5);i+=1;continue;
                }
                skullVertex(poseData,id,x,h,z,p[prev+i-1],v[oldN+i-1]);
                skullVertex(poseData,id,x,h,z,p[prev+i],v[oldN+i]);
                skullVertex(poseData,id,x,h,z,p[k],v[nowN+i]);
                skullVertex(poseData,id,x,h,z,p[k],v[nowN+i]);
                skullVertex(poseData,id,x,h,z,p[k-1],v[nowN+i-1]);
                skullVertex(poseData,id,x,h,z,p[prev+i-1],v[oldN+i-1]);
            }
            i+=1;
        }
    }
}
fn lidPoint(poseData:f32[:],id:i64,x:f64,y:f64,z:f64,s:f64,sign:f64,closure:f64,a:f64,r:f64){
    let u=sin(a);let v=cos(a)*sign;let ox=u*(0.085+r*0.012);
    let oy=v*(0.053*(1.0-closure)+r*(0.022+closure*0.053));
    let oz=0.079*sqrt(maxf(0.0,1.0-u*u*0.91-oy*oy/0.0065))*(1.0-r*0.82);
    smoothVertex(poseData,id,x+ox,y+oy+0.32*s*ox,z-oz+0.41*s*ox,u*0.62,v*(0.36+0.47*r),-1.0+r*0.61);
}
fn eyelids(poseData:f32[:],id:i64,x:f64,y:f64,z:f64,s:f64,closure:f64){
    var sign:f64= -1.0;while sign<=1.0{
        var i:i64=0;while i<20{
            let a=(i as f64)*0.157079633-1.570796327;let b=a+0.157079633;
            var j:i64=0;while j<4{
                let r=(j as f64)*0.25;let d=r+0.25;
                lidPoint(poseData,id,x,y,z,s,sign,closure,a,r);lidPoint(poseData,id,x,y,z,s,sign,closure,b,r);lidPoint(poseData,id,x,y,z,s,sign,closure,a,d);
                lidPoint(poseData,id,x,y,z,s,sign,closure,a,d);lidPoint(poseData,id,x,y,z,s,sign,closure,b,r);lidPoint(poseData,id,x,y,z,s,sign,closure,b,d);
                j+=1;
            }
            i+=1;
        }
        sign+=2.0;
    }
}
fn lipVertex(poseData:f32[:],id:i64,x:f64,h:f64,z:f64,gape:f64,a:f64,v:f64){
    let u=1.0-a*a;
    let p=skullPoint(0.428*a,-0.746+v*(0.012+gape*2.7)*u-0.029*a*a,gape);
    smoothVertex(poseData,id,x+p.x,h+p.y,z+p.z-0.004-0.002*u,a*0.58,v*0.17,-1.0);
}
fn lips(poseData:f32[:],id:i64,x:f64,h:f64,z:f64,gape:f64){
    var i:i64=0;while i<24{
        let a=(i as f64)/12.0-1.0;let b=a+1.0/12.0;
        var j:i64=0;while j<3{
            var low:f64= -1.42;var high:f64= -1.0;rigMaterial(id,0.36,0.255,0.318,-0.61);
            if j==1{low= -1.0;high=1.0;rigMaterial(id,0.046,0.034,0.059,0.09);}
            if j==2{low=1.0;high=1.42;}
            lipVertex(poseData,id,x,h,z,gape,a,low);lipVertex(poseData,id,x,h,z,gape,b,low);lipVertex(poseData,id,x,h,z,gape,b,high);
            lipVertex(poseData,id,x,h,z,gape,b,high);lipVertex(poseData,id,x,h,z,gape,a,high);lipVertex(poseData,id,x,h,z,gape,a,low);
            j+=1;
        }
        i+=1;
    }
}
// Fixed worker-local storage lives for the lifetime of the callback.
// No slice leaves its owner. Only a count and a final draw offset cross lanes.
export fn visitorWorker(ctx:c_ptr<void>)->c_ptr<void>{
    let id=(unsafe_c_bits(ctx) as i64)-1;let lane=rigMail+id*256;
    var stream:f32[786432];
    while true{
        waitSignal(lane);if get(lane+80)==0{break;}
        if get(lane+80)==2{
            buildFabric(stream[..fabricSize(id)*12],id,false);waitSignal(lane);
            uploadPose(id,stream[..]);sem_post(addr(lane+32));continue;
        }
        attendant(stream[..],visitors[..][id],id);sem_post(addr(lane+32));
        waitSignal(lane);
        uploadPose(id,stream[..]);sem_post(addr(lane+32));
    }
    return ctx;
}
fn startVisitors(){
    if eyeX<21.0 || eyeZ>56.0 || (!active && !arrivalShot()) || (eyeZ< -20.2 && cos(yaw)< -0.6) || (eyeZ>20.2 && cos(yaw)>0.6){return;}
    if !visitorReady{resetVisitors();}
    rigPending=true;var i:i64=0;while i<rigWorkers{
        let lane=rigMail+256*i;put(lane+80,1);sem_post(addr(lane));i+=1;
    }
}
fn drawVisitors(){
    if !rigPending{return;}
    flushMesh();
    var i:i64=0;while i<3{
        if i<rigWorkers{
            waitSignal(rigMail+256*i+32);reservePose(i);sem_post(addr(rigMail+256*i));
        }else{
            attendant(data[..],visitors[..][i],i);
            uploadSerialPose(data[..(poseCounts[..][8+i*poseStride]%4096)*12]);
        }
        i+=1;
    }
    i=0;while i<rigWorkers{waitSignal(rigMail+256*i+32);i+=1;}
    collectEyeMaterials();
    rigPending=false;
}
