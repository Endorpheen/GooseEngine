fn wingRoot(s:f64)->i64{if s<0.0{return 13;}return 14;}
fn wingOffset(s:f64)->i64{if s<0.0{return 0;}return 75;}
fn legRoot(s:f64)->i64{if s<0.0{return 8;}return 9;}
fn addTail(root:f64,length:f64,widthQ:f64){
    surfaceMode=1.0;bindPair(1,12,1);var k:i64= -4;
    while k<=4{
        let f=(k as f64)*0.25;
        quill(f*widthQ,0.0,root,f*length,0.14-0.09*f*f,length*(1.0-0.35*f*f),0.39*widthQ,0.091,0.27);
        k+=1;
    }
    surfaceMode=0.0;
}
fn bakeBirds(){
    let w=actors[0];let h=flock[..][0];let saveMap=vertexMap;let saveCount=countV;
    let c=rotC;let s=rotS;let span=armSpan;let mode=state;let threaded=geometryRunning;
    let oldBase=dynamicBase;let px=originX;let pz=originZ;let dark=silhouette;
    geometryRunning=false;modelOn=false;silhouette=false;restUsed=0;density=18.0;surfaceMode=0.0;
    actors[0].x=0.0;actors[0].y=0.0;actors[0].z=0.0;actors[0].life=0.0;
    armSpan=1.0;state=0;
    beginRest(0);bird(0.0);endRest(0);
    flock[0].x=0.0;flock[0].y=0.0;flock[0].z=0.0;flock[0].s=0.0;flock[0].c=1.0;
    flock[0].dive=0.0;flock[0].flash=0.0;flock[0].hp=1;
    beginRest(1);pelican(0,0.0);endRest(1);
    bakeGarden();
    bakePortals();
    bakeForest();
    if warpCache{bakeInterior();}
    if forgedArmor{beginRest(32);bindRigid(0);cuirass(joint(0.0,0.0,0.0));endRest(32);}
    if gpuRacks{bakeRacks();}
    actors[0]=w;flock[0]=h;geometryRunning=threaded;plumeCount=0;silhouette=dark;
    vertexMap=saveMap;countV=saveCount;dynamicBase=oldBase;originX=px;originZ=pz;
    armSpan=span;state=mode;rotC=c;rotS=s;surfaceMode=0.0;
}
var stridePhase:f64=0.0;var gaitWeight:f64=0.0;var poseClock:f64= -1.0;
var lastBirdX:f64=0.0;var lastBirdZ:f64=0.0;var leanAngle:f64=0.0;var spreadAngle:f64=0.0;
fn poseWarden(t:f64){
    let actor=actors[0];let x=actor.x;let y=actor.y;let z=actor.z;
    let dt=clamp(t-poseClock,0.0,0.08);let dx=x-lastBirdX;let dz=z-lastBirdZ;
    let dist=sqrt(dx*dx+dz*dz);
    if poseClock<0.0 || t<poseClock || dist>1.5{stridePhase=0.0;gaitWeight=0.0;leanAngle=0.0;spreadAngle=0.0;}
    else{
        let speed=dist/maxf(0.001,dt);
        stridePhase+=dist*5.2;
        gaitWeight+=(sat01(speed*0.48)-gaitWeight)*dt*8.6;
        leanAngle+=(clamp((dx*rotC+dz*rotS)*2.1,-0.17,0.17)-leanAngle)*dt*6.2;
    }
    poseClock=t;lastBirdX=x;lastBirdZ=z;
    var target:f64=0.0;if state==3{target=0.23;}if state==4{target= -0.29;}
    spreadAngle+=(target-spreadAngle)*dt*8.5;
    let gait=sin(stridePhase)*gaitWeight;let impact=maxf(0.0,actor.life);
    let breath=sin(t*3.1);let recoil=impact*sin(impact*27.0);
    let center=joint(0.0,0.0,0.0);worldRoot(x,y,z,rotC,rotS);
    poseJoint(1,0,center,joint(0.052*gait,0.025*absf(gait),0.0),0.027*breath-0.07*gaitWeight+recoil*0.28,0.038*gait,leanAngle-0.067*gait,1.0,1.0+0.013*breath);
    var j:i64=2;while j<=5{
        let u=((j-2) as f64)*0.25;
        let p=joint(-0.45*u-0.19*sin(u*3.2),u*1.77,-0.13-u*0.41);
        bendJoint(j,j-1,p,0.019*sin(t*3.1-u)+0.23*recoil+spreadAngle*0.19,0.024*sin(t*2.7-u*2.0),0.013*sin(t*3.8-u*1.8));
        j+=1;
    }
    let head=joint(-0.46,1.81,-0.64);
    if shapedBill{transforms[6]=composePose(transforms[..][5],billHinge(head,billAngle(t,impact,spreadAngle)));}
    else{bendJoint(6,5,joint(-0.51,1.71,-0.79),-0.073*maxf(0.0,sin(t*4.2))-impact*0.92-0.18*maxf(0.0,spreadAngle),0.0,-0.14*impact);}
    let blink=clamp(0.86+0.12*breath-0.71*maxf(0.0,cos(t*1.52+1.9)*56.0-55.0),0.14,1.0);
    poseJoint(7,5,joint(-0.46,1.854,-0.64),center,0.0,0.0,0.0,1.0,blink/0.98);
    bendJoint(12,1,joint(0.0,0.0,0.62),0.14*sin(t*4.33),-0.21*gait+0.12*sin(t*3.6),0.06*breath);
    var side:f64= -1.0;while side<=1.0{
        let leg=legRoot(side);let step=maxf(0.0,side*gait);
        poseJoint(leg,0,joint(side*0.31,-0.39,0.0),joint(0.0,0.098*step,0.0),side*0.36*cos(stridePhase)*gaitWeight,0.0,0.0,1.0,1.0);
        bendJoint(leg+2,leg,joint(side*0.31,-0.92,0.0),0.28*step-side*0.32*cos(stridePhase)*gaitWeight,0.0,0.0);
        let wing=wingRoot(side);let pivot=joint(0.23*side,0.13,0.0);
        let flap=0.105*sin(t*4.2+side*0.13)+spreadAngle-0.21*impact;
        poseJoint(wing,1,pivot,center,0.0,side*0.04*sin(t*3.97),side*flap,armSpan,1.0);
        var k:i64=0;while k<76{
            let u=(k%19) as f64;let phase=u*0.29+((k/19) as f64)*0.76;
            let flutter=0.022*sin(t*6.4-phase)+0.011*sin(t*11.36+phase*2.58);
            let id=wing+2+wingOffset(side)+k;
            bendJoint(id,wing,pivot,flutter,side*flutter,side*(flutter+0.019*sin(t*4.2-phase)));
            k+=1;
        }
        side+=2.0;
    }
    j=0;while j<24{bendJoint(167+j,5,head,0.077*sin(t*4.62+(j as f64)*0.26),0.0,0.039*cos(t*4.1+(j as f64)));j+=1;}
    j=0;while j<6{bendJoint(191+j,1,center,0.027*sin(t*4.8+(j as f64)*0.413),0.0,0.018*breath);j+=1;}
    queueSkin(0,197,impact*0.59);
}
fn sat01(x:f64)->f64{return clamp(x,0.0,1.0);}
fn posePelican(h:Hunter,id:i64,t:f64,model:i64){
    let phase=12.8*t+1.2*(id as f64);let flap=sin(phase);let hit=maxf(0.0,h.flash);
    let dive=maxf(0.0,sin(h.dive*8.95));let p=joint(0.0,0.0,0.0);
    worldRoot(h.x,h.y,h.z,h.c,h.s);
    bendJoint(1,0,p,0.048*flap-0.19*dive+hit*1.52,0.0,0.079*sin(phase*0.54));
    var k:i64=2;while k<=5{
        poseJoint(k,k-1,joint(0.0,0.095*((k-2) as f64),-0.183),joint(0.0,0.0,-0.062*dive),0.026*cos(phase-0.3*(k as f64))+0.2*hit,0.024*sin(phase*0.45),0.0,1.0,1.0);k+=1;
    }
    bendJoint(6,5,joint(0.0,0.33,-0.352),-0.31*dive-0.072*maxf(0.0,cos(phase)),0.0,0.0);
    let blink=1.0-0.81*sat01((cos(phase*0.17)-0.994)*173.0);
    poseJoint(7,5,joint(0.0,0.433,0.0),p,0.0,0.0,0.0,1.0,blink);
    bendJoint(12,1,joint(0.0,0.0,0.29),0.16*sin(phase-0.96),0.17*cos(phase*0.42),0.0);
    var side:f64= -1.0;while side<=1.0{
        let leg=legRoot(side);bendJoint(leg,1,joint(0.12*side,-0.2,0.0),0.23*flap+0.61*dive,side*0.071,0.0);
        bendJoint(leg+2,leg,joint(0.12*side,-0.37,0.0),0.21*flap,0.0,0.0);
        let w=wingRoot(side);let shoulder=joint(0.13*side,0.044,0.0);
        bendJoint(w,1,shoulder,0.081*cos(phase),side*0.082*cos(phase),side*(0.62*flap+0.22*dive));
        k=0;while k<7{
            let f=k as f64;
            bendJoint(15+7*(w-13)+k,w,shoulder,0.14*sin(phase-f*0.26),0.0,side*(0.159*sin(phase-0.18*f)-0.074*flap));
            k+=1;
        }
        side+=2.0;
    }
    queueSkin(model,29,hit*4.8);
}
var fireAnchors:PlumeMotion[29];
fn attachedFire(bone:i64,p:Joint,r:f64,h:f64,wind:f64,id:i64,t:f64){
    let u=transformed(transforms[..][bone],p);let attached=modelOn;modelOn=false;
    let motion=followSource(fireAnchors[..][id],u,t);fireAnchors[id]=motion;
    let air=joint(wind*4.1,0.0,0.31*sin(t*3.1+u.x));
    let tip=plumeDrift(motion.velocity,air,h);let index=plumeCount;
    seededFlame(u.x,u.y,u.z,r,tip.y,tip.x,(bone as f64)*2.39996+p.x*4.7+p.z*2.35);
    if plumeCount>index{plumes[index].drift=tip.z;}
    modelOn=attached;
}
