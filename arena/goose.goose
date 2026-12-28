// Sweep the edges around the shaft. The last edge pair stops before the
// shaft tip so the two terminal triangles retain both area and UV span.
fn vaneRing(root:Joint,span:Joint,widthQ:f64,curl:f64,phase:f64,arch:f64,i:i64,sections:i64)->VaneRing{
    var t=(i as f64)/(sections as f64);
    var v=t;if i==sections{v-=0.36/(sections as f64);}
    if roundTips{
        t=ribbonStation(t);v=t;
        if i==sections{
            let tangentEnd=joint(span.x,span.y-curl,span.z+arch);
            let step=1.0-ribbonStation(1.0-1.0/(sections as f64));
            v=1.0-ribbonCapGap(widthQ*1.46,tangentEnd,step);
        }
    }
    let bow=t*(1.0-t);let edgeBow=v*(1.0-v);
    let wave=sin(phase+v*5.7);
    var bulge=sqrt(4.0*bow)*(1.12-0.39*t);
    if roundTips{bulge=4.0*bow*(1.12-0.39*t);}
    let shaft=joint(root.x+t*span.x,root.y+t*span.y+curl*bow,root.z+t*span.z-arch*bow-widthQ*0.127*bulge);
    let center=joint(root.x+v*span.x,root.y+v*span.y+curl*edgeBow,root.z+v*span.z-arch*edgeBow);
    let tangent=span.y+curl*(1.0-2.0*v);
    let axis=unitJoint(joint(-tangent,span.x,0.0));
    let twist=0.28*(v-0.41)+0.085*wave;
    let across=joint(axis.x,axis.y,twist);
    var r=widthQ*sqrt(4.0*edgeBow)*(1.12-0.39*v);
    if i==0{r=0.14*widthQ;}
    var notchA=maxf(0.0,sin(v*41.7+phase));var notchB=maxf(0.0,sin(v*31.7-phase));
    if roundTips{
        let h=1.0/(sections as f64);let u=(i as f64)*h;
        let a=ribbonStation(maxf(0.0,u-h));let b=ribbonStation(minf(1.0,u+h));
        let spacing=maxf(v-a,b-v);
        if i>0 && i<sections{r*=ribbonWidthGain(v,a,b);}
        notchA=ribbonScallop(notchA,41.7*spacing);notchB=ribbonScallop(notchB,31.7*spacing);
    }
    let split=0.11*notchA;
    let left=offsetJoint(center,across,-r*(0.84+0.056*wave-split));
    let right=offsetJoint(center,across,r*(1.13+0.076*cos(v*9.31-phase)-0.107*notchB));
    return VaneRing{shaft:shaft,left:left,right:right,t:t,v:v};
}
fn vanePoint(worker:bool,p:Joint,n:Joint,u:f64,v:f64){
    let light=0.76+0.22*v-absf(u)*(0.13+0.06*v);
    batchPoint(worker,p.x,p.y,p.z,u,v,light,n);
}
fn vane(worker:bool,x:f64,y:f64,z:f64,dx:f64,dy:f64,dz:f64,widthQ:f64,curl:f64,heat:f64){
    var sections:i64=6;if curl< -0.3 || absf(dx)>0.88{sections=12;}
    let phase=19.84*heat+widthQ*47.0;
    let root=joint(x,y,z);let span=joint(dx,dy,dz);
    let arch=minf(0.44,widthQ*1.22+0.19*jlength(span));
    let soot=0.42+0.29*heat;
    batchMaterial(worker,soot,soot*0.81,soot*0.66,0.058+0.126*heat);
    var p=vaneRing(root,span,widthQ,curl,phase,arch,0,sections);
    var q=vaneRing(root,span,widthQ,curl,phase,arch,1,sections);
    var f=ribbonFrame(p,p,q);
    var i:i64=1;while i<=sections{
        var after=q;if i<sections{after=vaneRing(root,span,widthQ,curl,phase,arch,i+1,sections);}
        let g=ribbonFrame(p,q,after);
        var side:f64= -1.0;while side<=1.0{
            var a=p.left;var b=q.left;if side>0.0{a=p.right;b=q.right;}
            var na=f.left;var nb=g.left;if side>0.0{na=f.right;nb=g.right;}
            vanePoint(worker,p.shaft,f.center,0.0,p.t);vanePoint(worker,a,na,side,p.v);vanePoint(worker,q.shaft,g.center,0.0,q.t);
            vanePoint(worker,q.shaft,g.center,0.0,q.t);vanePoint(worker,a,na,side,p.v);vanePoint(worker,b,nb,side,q.v);
            side+=2.0;
        }
        p=q;q=after;f=g;i+=1;
    }
}
fn wings(x:f64,y:f64,z:f64,t:f64,worker:bool){
    var side:f64= -1.0;
    while side<=1.0{
        var wave=sin(t*4.2+side*0.13)*0.38;if state==3{wave+=0.71;}if state==4{wave-=1.12;}
        var layer:i64=0;
        while layer<4{
            let a=layer as f64;
            var i:i64=0;
            while i<19{
                let s=(i as f64)/18.0;
                let b=0.73+s*0.33;
                let noiseA=noise(s,a);
                let out=armSpan*(2.73+0.91*sin(s*2.9)+0.36*noiseA)*(1.0-a*0.158);
                let hl=0.32+0.63*noiseA;
                let lift=(0.06+2.57*s+wave*b+0.17*noiseA+0.091*sin(t*6.4-5.3*s-0.58*a)+0.029*sin(t*11.36+s*14.2))*(1.0-a*0.144);
                let root=0.23+0.48*s;
                let qx=x+side*root;let qy=y+0.06+s*0.32;let qz=z+0.15-0.116*a;
                if worker || (!geometryRunning && !skinReady){
                if bindingMesh{bindPair(wingRoot(side),wingRoot(side)+2+layer*19+i+wingOffset(side),1);}
                if !worker{surfaceMode=1.0;}
                vane(worker,qx,qy,qz,side*(out-root),lift-0.22,0.36-0.66*s,0.168-a*0.014,-1.62+0.38*a,hl+0.15-0.066*a);
                if !worker{surfaceMode=0.0;}
                }
                if !worker && layer==0 && i%2==0{
                    let r=0.146+noiseA*0.082;let h=0.41+0.77*noiseA+0.156*sin(t*8.6+s*31.7);
                    let wind=side*(0.16+wave*0.18+0.114*sin(t*6.5+s*18.1));
                    if skinReady{
                        let baseLift=0.06+2.57*s+0.38*sin(side*0.13)*b+0.17*noiseA-0.091*sin(5.3*s)+0.029*sin(s*14.2);
                        let tip=joint(side*(2.73+0.91*sin(s*2.9)+0.36*noiseA)*0.974,0.06+s*0.32+baseLift-0.32,0.51-0.66*s);
                        var anchor=i/2;if side>0.0{anchor+=10;}
                        attachedFire(wingRoot(side)+2+wingOffset(side)+i,tip,r,h,wind,anchor,t);
                    }else{flame(x+side*out*0.94,qy+lift-0.47,qz+0.38-0.66*s,r,h,wind);}
                }
                i+=1;
            }
            layer+=1;
        }
        side+=2.0;
    }
}
// Variable radius neck loft with a shallow S curve.
fn neckMesh(x:f64,y:f64,z:f64,bob:f64){
    var j:i64=0;
    while j<18{
        let a=(j as f64)/18.0;let b=a+1.0/18.0;
        let u=x-0.45*a-0.19*sin(3.2*a);let v=x-0.45*b-0.19*sin(3.2*b);
        let p=y+1.77*a+bob*a;let q=y+1.77*b+bob*b;
        let r=0.22+0.23*(1.0-a)*(1.0-a)+0.055*cos(a*6.28);
        let k=0.22+0.23*(1.0-b)*(1.0-b)+0.055*cos(b*6.28);
        var i:i64=0;
        while i<24{
            let theta=(i as f64)*0.261799;
            let c=cos(theta);let s=sin(theta);let d=cos(theta+0.261799);let e=sin(theta+0.261799);
            let f=z-a*0.41;let g=z-b*0.41;
            let slope=(0.46*(1.0-a)+0.3454*sin(a*6.28))/(1.77+bob);let sx=(0.45+0.608*cos(a*3.2))/(1.77+bob);let sz=0.41/(1.77+bob);
            let endSlope=(0.46*(1.0-b)+0.3454*sin(b*6.28))/(1.77+bob);let endX=(0.45+0.608*cos(b*3.2))/(1.77+bob);
            let m=slope+c*sx+s*sz;let n=slope+d*sx+e*sz;
            curved(u+c*r,p,f+s*r,c,m,s);curved(u+d*r,p,f+e*r,d,n,e);curved(v+c*k,q,g+s*k,c,endSlope+c*endX+s*sz,s);
            curved(v+c*k,q,g+s*k,c,endSlope+c*endX+s*sz,s);curved(u+d*r,p,f+e*r,d,n,e);curved(v+d*k,q,g+e*k,d,endSlope+d*endX+e*sz,e);
            i+=1;
        }
        j+=1;
    }
}
fn bird(t:f64){
    let firstFlame=plumeCount;
    let x=actors[0].x;let y=actors[0].y;let z=actors[0].z;
    let hit=maxf(0.0,actors[0].life)*0.59;
    let bob=sin(t*3.1)*0.056;
    let neck=x-0.46;let head=y+1.81+bob;
    let gape=maxf(0.0,sin(t*4.2))*0.017+maxf(0.0,actors[0].life)*0.273;
    let eyelid=clamp(0.86+0.12*sin(t*3.1)-0.71*maxf(0.0,cos(t*1.52+1.9)*56.0-55.0),0.14,1.0);
    if skinReady{poseWarden(t);}else if geometryRunning{wingY=y;wingTime=t;reserveGeometry(21888);}
    wings(x,y,z,t,false);
    if !skinReady{
    if bindingMesh{bindRigid(1);addTail(0.65,0.42,0.28);}
    var side:f64= -1.0;
    while side<=1.0{
        if bindingMesh{bindPair(legRoot(side),legRoot(side)+2,3);}
        let a=x+side*0.31;let step=maxf(0.0,side*sin(t*6.2))*0.11;
        material(0.83,0.31,0.083,0.27);
        oval(a,y-0.73+step,z,0.116,0.41,0.102,side*0.024,0.0,10);
        oval(a,y-1.0+step,z-0.135,0.25,0.076,0.31,0.03,0.33,10);
        var i:i64=0;
        while i<3{
            let off=((i as f64)-1.0)*0.13;
            oval(a+off,y-1.02+step,z-0.34+off*off*3.0,0.067,0.035,0.21,0.0,0.0,7);i+=1;
        }
        side+=2.0;
    }
    if bindingMesh{bindRigid(1);}
    material(0.97+hit,0.85+hit,0.7+hit,0.16);
    oval(x,y,z,0.84,0.76,0.84,0.04,0.14,24);
    if bindingMesh{bindPair(1,5,2);}
    neckMesh(x,y,z-0.13,bob);
    // Stagger the short throat feathers along the same moving neck centerline.
    surfaceMode=1.0;var row:i64=0;
    while row<4{
        let a=0.652+0.046*(row as f64);let cx=x-0.45*a-0.19*sin(3.2*a);
        let rr=0.22+0.23*(1.0-a)*(1.0-a)+0.055*cos(a*6.28);
        var k:i64=0;while k<13{
            let theta=((k as f64)-6.0+0.45*((row%2) as f64))*0.251;
            let sx=sin(theta);let sz= -cos(theta);let f=noise(theta,a);
            let spread=0.061+0.032*f+0.014*sin(t*4.0+theta);
            quill(cx+sx*rr,y+(1.77+bob)*a,z-0.13-0.41*a+rr*sz,sx*spread+0.022,-0.175-f*0.073,sz*spread+0.038,0.057,0.032,f*0.17);
            k+=1;
        }
        row+=1;
    }
    surfaceMode=0.0;
    if bindingMesh{bindRigid(5);}
    oval(neck,head,z-0.64,0.436,0.4,0.411,0.026,0.06,24);
    surfaceMode=1.0;
    var j:i64=0;
    while j<6{
        if bindingMesh{bindPair(1,191+j,1);}
        let sway=0.021*sin(t*4.8+(j as f64)*0.413);
        var k:i64=0;
        while k<15{
            let jitter=noise(k as f64,j as f64)-0.5;
            let angle=((k as f64)-7.0+0.49*((j%2) as f64)+jitter*0.25)*0.193;
            let a=(j as f64)/6.0;
            let r=0.74+0.11*sin(3.14*a)+sway;
            let start=x+r*sin(angle);let h=y+0.42-a*0.83+jitter*0.081;
            let front=z-r*cos(angle);
            quill(start,h,front,0.14*sin(angle)+sway+0.077*jitter,-0.397+jitter*0.098-0.039*sin(angle*14.37),0.071,0.127,0.1,0.08+noise(angle,a)*0.46);
            k+=1;
        }
        j+=1;
    }
    surfaceMode=0.0;
    var crest:i64=0;
    while crest<24{
        if bindingMesh{bindPair(5,167+crest,1);}
        let theta=(crest as f64)*0.261799388;let ca=cos(theta);let sa=sin(theta);
        let f=noise(theta,1.42);let curl=sin(t*3.1+theta)*0.04;
        surfaceMode=1.0;
        quill(neck+ca*0.35,head+0.061+f*0.07+minf(0.0,sa)*0.18,z-0.64+sa*0.31,ca*(0.175+curl)+0.124,-0.41-0.12*f,sa*0.11+0.127,0.072,0.143,f*0.41);
        surfaceMode=0.0;crest+=1;
    }
    if shapedBill{
        var opening=0.0;if !bindingMesh{opening=billAngle(t,maxf(0.0,actors[0].life),0.0);}
        wardenBill(joint(neck,head,z-0.64),opening);
    }else{
    // Blackened bill seam, amber upper ridge and paired hot eyes.
    if bindingMesh{bindRigid(6);}
    material(0.3,0.077,0.025,0.16);
    oval(neck-0.328,head-0.155-gape,z-0.993,0.37,0.087,0.212,0.09,0.17,16);
    iron();oval(neck-0.328,head-0.112-0.5*gape,z-1.007,0.377,0.038+0.49*gape,0.212,0.068,0.12,16);
    if bindingMesh{bindRigid(5);}
    material(1.32,0.565,0.071,0.097);
    oval(neck-0.327,head-0.057,z-1.004,0.384,0.111,0.219,0.114,0.39,18);
    iron();oval(neck-0.43,head-0.011,z-1.171,0.045,0.022,0.021,0.005,0.0,7);
    }
    side= -1.0;
    while side<=1.0{
        let ex=neck-0.085+side*0.218;let ez=z-0.916-side*0.072;
        iron();oval(ex,head+0.049,ez,0.134,0.112,0.078,side*0.01,0.0,13);
        if bindingMesh{bindRigid(7);}
        material(2.72,0.57,0.02,0.0);oval(ex-0.017,head+0.044,ez-0.054,0.083,0.057*eyelid,0.046,side*0.024,0.0,11);
        gold();oval(ex-0.021,head+0.044,ez-0.095,0.018,0.041*eyelid,0.016,0.0,0.0,7);
        if bindingMesh{bindRigid(5);}
        material(0.26,0.145,0.065,0.38);oval(ex,head+0.147,ez-0.018,0.172,0.072,0.075,side*0.126,0.17,13);
        side+=2.0;
    }
    j=0;
    while j<5{
        if bindingMesh{bindPair(1,5,2);}
        let a=(j as f64)*0.056;
        material(0.25,0.143,0.062,0.32);if j==1 || j==4 {gold();}
        oval(x-0.414,y+0.792+a,z-0.356,0.325-a*0.13,0.062,0.315,0.0,0.0,18);
        j+=1;
    }
    j=0;
    }
    if bindingMesh{bindRigid(5);}
    var crestIndex:i64=0;
    while crestIndex<9 {
        let a=(crestIndex as f64)/8.0-0.5;
        if !skinReady{quill(neck+a*0.47,head+0.227,z-0.65,a*0.48+0.23,0.52-a*a*0.84,0.27,0.098,0.06,0.89);}
        let plume=0.63-0.24*a+0.11*sin(t*5.0+a*11.0);
        if skinReady{attachedFire(5,joint(-0.46+a*0.54,2.07,-0.64),0.146,plume,0.23,20+crestIndex,t);}
        else{flame(neck+a*0.54,head+0.26,z-0.64,0.146,plume,0.23);}
        crestIndex+=1;
    }
    if bindingMesh{return;}
    if film==0 && lightning<=0.001 && plumeCount>firstFlame{
        let glow=flameLight(plumes[firstFlame..plumeCount],t);
        // Keep the effective point in front of the opaque chest.
        let hot=offsetJoint(joint(x,y+1.04,z),vectorTo(joint(x,y+1.04,z),glow.center),0.63);
        setEmitter(hot.x+1.65*rotS,hot.y,hot.z-1.65*rotC,0.34+0.27*glow.power);
    }
    var i:i64=0;
    while i<28{
        let a=(i as f64)*2.39996;let r=1.25+0.27*sin(a*8.0);
        seededFlame(x+r*cos(a),y-1.06,z+r*sin(a),0.204,0.51+0.29*sin(7.0*t+a),0.18*sin(2.0*t+a),(i as f64)*2.39996);
        i+=1;
    }
    wardenEmbers(firstFlame,t,skinReady);
}
var sparks:Ember[284];var sparkTime:f64= -1.0;var sparksPending:bool=false;
fn wardenEmbers(first:i64,t:f64,anchors:bool){
    let count=plumeCount-first;
    if count<=0{return;}
    let reset=sparkTime<0.0 || t<sparkTime || t-sparkTime>0.25;
    sparkTime=t;
    var i:i64=0;while i<284{
        var e=sparks[..][i];
        if reset || t-e.birth>=e.life{
            let slot=(i*17)%count;
            let p=plumes[..][first+slot];
            var velocity=joint(0.0,0.0,0.0);
            if anchors && slot<29{velocity=fireAnchors[..][slot].velocity;}
            var birth=t;
            if !reset{birth=e.birth+e.life;}
            let k=i as f64;
            e=launchEmber(p,velocity,k+floor(birth*11.0)*0.618034,birth);
            if reset{e.birth=t-noise(k,5.7)*e.life;}
            sparks[i]=e;
        }
        i+=1;
    }
    sparksPending=true;
    if film!=0{drawSparks();}
}
var exposeSparks:bool=false;
fn sparkExposure(){
    if !exposeSparks{return;}
    let eye=joint(eyeX,eyeY,eyeZ);
    var i:i64=0;while i<sparks.len{emberExposure(sparks[..][i],sparkTime,eye);i+=1;}
}
// Keep volatile cores out of the refittable prefix. Film silhouettes draw inline.
fn drawSparks(){
    if !sparksPending{return;}
    sparksPending=false;
    exposeSparks=shutterTrails;
    let attached=modelOn;modelOn=false;
    changingTopology();
    var i:i64=0;while i<sparks.len{drawEmber(sparks[..][i],sparkTime);i+=1;}
    modelOn=attached;
}
fn effects(t:f64){
    countV=staticCount;
    if floorCheck>0{markerGeometry();}
    let savedC=rotC;let savedS=rotS;machines(t);rotC=savedC;rotS=savedS;
    drawEnemies(t);mark(3);
    if active || arrivalReady{if bossLive{attacks(t);}supplies(t);weaponRacks(t);}
    forgeWheel(0.0,3.7,11.0,1.36,t*0.18);
    var i:i64=1;
    while i<64{
        if actors[..][i].life>0.0 && actors[..][i].life<1.967{
            drawProjectile(i,t);
        }
        i+=1;
    }
    i=0;
    while i<96{
        let k=i as f64;
        let a=noise(k,7.0);let b=noise(k,4.0);
        var x=2.78+a*1.39;
        if i%2==0{x=-x;}
        let z=24.9*b-12.4;
        let f=0.5+0.5*sin(k+t*3.0);
        material(1.56,0.36+f*0.53,0.05,0.37);
        if i%9==0 {flame(x,-0.08,z,0.076,0.18+f*0.31,0.09);}
        i+=1;
    }
}
fn animate(t:f64){
    actors[0].x=0.42*sin(t*0.93);
    actors[0].y=1.38+0.045*sin(t*6.2)+maxf(0.0,actors[0].life)*0.87;
    actors[0].z=0.34*cos(t*0.93);
}
var plumes:Plume[256];
var plumeCount:i64=0;
fn flame(x:f64,y:f64,z:f64,r:f64,h:f64,bend:f64){
    seededFlame(x,y,z,r,h,bend,4.7*x+2.35*z);
}
fn seededFlame(x:f64,y:f64,z:f64,r:f64,h:f64,bend:f64,seed:f64){
    if plumeCount>=256 || h<=0.0 || r<=0.0{return;}
    var u=x;var v=z;
    if modelOn{u=modelX(x,z);v=modelZ(x,z);}
    plumes[plumeCount]=Plume{x:u,y:y,z:v,r:r,h:h,b:bend,smoke:false,seed:seed,drift:0.0};
    plumeCount+=1;
}
fn flushFire(){
    fireStart=countV;
    // Snapshot emitters in producer order before smoke is appended and
    // camera sorting interleaves it with the original flames.
    reflectedCount=0;
    if plumeRays{
        while reflectedCount<plumeCount{
            packPlume(reflectedCount,plumes[..][reflectedCount]);reflectedCount+=1;
        }
    }
    let fires=plumeCount;var i:i64=0;
    while i<fires && plumeCount<256{
        let p=plumes[..][i];
        if p.h>0.001 && p.r>0.11{
            plumes[plumeCount]=Plume{x:p.x+0.57*p.b,y:p.y+0.32*p.h,z:p.z+0.57*p.drift,r:p.r*1.94,h:p.h*1.59,b:p.b*1.33,smoke:true,seed:p.seed,drift:p.drift*1.33};
            plumeCount+=1;
        }
        i+=1;
    }
    // Composite the proxy centers back to front in camera space.
    var depth:f64[256];i=0;let sx=sin(yaw)*cos(pitch);let sy=sin(pitch);let sz=cos(yaw)*cos(pitch);
    while i<plumeCount{
        let p=plumes[..][i];let d=(p.x+0.5*p.b)*sx+(p.y+0.5*p.h)*sy+(p.z+0.5*p.drift)*sz;
        var j=i;while j>0{
            if depth[..][j-1]>=d{break;}
            depth[j]=depth[..][j-1];plumes[j]=plumes[..][j-1];j-=1;
        }
        depth[j]=d;plumes[j]=p;i+=1;
    }
    i=0;while i<plumeCount{
        let p=plumes[..][i];emitPlume(p.x,p.y,p.z,p.r,p.h,p.b,p.drift,p.smoke,p.seed);i+=1;
    }
    plumeCount=0;
}
fn quill(x:f64,y:f64,z:f64,dx:f64,dy:f64,dz:f64,widthQ:f64,curl:f64,heat:f64){
    let saved=surfaceMode;surfaceMode=1.0;
    vane(false,x,y,z,dx,dy,dz,widthQ,curl,heat);
    surfaceMode=saved;
}
var wingY:f64=0.0;var wingTime:f64=0.0;
export fn featherJob(ctx:c_ptr<void>)->c_ptr<void>{
    while true{
        waitSignal(geometryQueue);
        let count=get(geometryQueue+80);
        if count==0{break;}
        let start=geometryOutput;
        wings(geometryX,wingY,geometryZ,wingTime,true);
        if geometryOutput-start!=count*48 || geometryUsed!=0{finish(91);}
        sem_post(addr(geometryQueue+32));
    }
    return ctx;
}

var shapedBill:bool=true;
fn billAngle(t:f64,impact:f64,spread:f64)->f64{
    return clamp(0.064*maxf(0.0,sin(t*4.2))+impact*0.81+0.29*maxf(0.0,spread),0.0,0.53);
}
fn billHinge(head:Joint,angle:f64)->Transform{
    return hingeFrame(joint(head.x-0.168,head.y-0.112,head.z-0.126),joint(-0.8,0.0,-0.6),joint(0.0,-1.0,0.0),angle);
}
fn wardenBill(head:Joint,angle:f64){
    if bindingMesh{bindRigid(6);}
    billShell(head,true,angle);
    if bindingMesh{bindRigid(5);}
    billShell(head,false,0.0);
}
fn billShell(head:Joint,lower:bool,angle:f64){
    var grid:ShellPoint[322];let axisBill=joint(-0.8,0.0,-0.6);
    let hinge=billHinge(head,angle);let side=joint(0.6,0.0,-0.8);
    var length=0.687;var sign=1.0;if lower{length=0.657;sign= -1.0;}
    let base=joint(head.x,head.y-0.112,head.z);
    var j:i64=0;while j<=17{
        let a=3.141592653589793*(j as f64)/17.0;let t=0.5-0.5*cos(a);
        let distance=0.172+length*t;
        let root=1.0-t;let round=sin(a);
        let envelope=round*(1.32-0.32*round*round);
        var width=(0.163+0.127*root*root+0.009*sin(8.0*t+1.62))*envelope;
        var depth=0.086+0.308*root*root;
        if lower{width=0.183*round;depth=0.101;}
        let hook=maxf(0.0,t-0.68);
        var line=0.006*sin(t*4.1)-0.057*t-0.49*hook*hook+sign*0.012;
        if lower{line= -0.014-0.102*t;}
        var count:i64=20;if j==0 || j==17{count=1;}
        var i:i64=0;while i<count{
            let phi=6.283185307179586*(i as f64)/20.0;
            let c=cos(phi);let s=sin(phi)*sign;
            let nail=clamp((t-0.817)*8.1,0.0,1.0);
            let pit=(t-0.409)/0.101;
            let rim=(s-0.309)*5.5;
            let hole=pit*pit+rim*rim;
            var inset=0.0;var shade=1.0;
            if !lower{
                inset=0.031*maxf(0.0,1.0-hole)-0.006*maxf(0.0,1.0-absf(hole-1.0));
                shade=clamp(hole*1.35,0.052,1.0);
            }
            var rise=0.018+s*(depth-0.018)*(0.84+0.16*s*s)-inset;
            var pigment=joint(1.36-0.26*nail,0.49+0.174*s-0.23*nail,0.063+0.065*s);
            if lower{pigment=joint(0.635-0.17*nail,0.237+0.095*s,0.069);rise=(0.018+s*(depth-0.018))*round/maxf(envelope,0.000001);}
            if s< -0.001{rise=0.018*maxf(0.0,1.0+3.1*s)+s*0.009;pigment=joint(0.189,0.039,0.024);}
            let p=offsetJoint(offsetJoint(base,axisBill,distance),side,c*width);
            let pos=transformed(hinge,joint(p.x,p.y+line+sign*rise*envelope,p.z));
            var index=1+(j-1)*20+i;var n=axisBill;
            if j==0{index=0;n=joint(0.8,0.0,0.6);}if j==17{index=321;}
            grid[index]=ShellPoint{p:pos,tint:offsetJoint(joint(0.0,0.0,0.0),pigment,shade),n:rotateBy(hinge,n)};
            i+=1;
        }
        j+=1;
    }
    var k:i64=1;while k<321{let n=shellNormal(grid[..],20,16,k);let v=grid[..][k];grid[k]=ShellPoint{p:v.p,tint:v.tint,n:n};k+=1;}
    closedShell(grid[..],20,16,0.153);
}
