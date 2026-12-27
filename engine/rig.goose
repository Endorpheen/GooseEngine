// Local joint coordinates. The pole specifies the preferred bending plane.
struct Joint {x:f64,y:f64,z:f64}
fn joint(x:f64,y:f64,z:f64)->Joint{return Joint{x:x,y:y,z:z};}
fn offsetJoint(a:Joint,b:Joint,k:f64)->Joint{return joint(a.x+b.x*k,a.y+b.y*k,a.z+b.z*k);}
fn vectorTo(a:Joint,b:Joint)->Joint{return offsetJoint(b,a,-1.0);}
fn jdot(a:Joint,b:Joint)->f64{return a.x*b.x+a.y*b.y+a.z*b.z;}
fn jcross(a:Joint,b:Joint)->Joint{return joint(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x);}
fn jlength(a:Joint)->f64{return sqrt(jdot(a,a));}
fn unitJoint(a:Joint)->Joint{
    let k=1.0/maxf(0.00000001,jlength(a));return joint(k*a.x,k*a.y,k*a.z);
}
fn bendPlane(axis:Joint,pole:Joint)->Joint{
    var t=offsetJoint(pole,axis,-jdot(axis,pole));
    if jdot(t,t)<0.00001{t=jcross(axis,joint(0.0,1.0,0.0));if jdot(t,t)<0.00001{t=jcross(axis,joint(1.0,0.0,0.0));}}
    return unitJoint(t);
}
struct Chain {root:Joint,hinge:Joint,tip:Joint}
fn solveLimb(root:Joint,target:Joint,pole:Joint,upper:f64,lower:f64)->Chain{
    let line=vectorTo(root,target);var axis=unitJoint(line);
    if jlength(line)<0.000001{axis=joint(0.0,-1.0,0.0);}
    let distance=clamp(jlength(line),absf(upper-lower)+0.00001,upper+lower-0.00001);
    let along=(upper*upper-lower*lower+distance*distance)/(2.0*distance);
    let side=sqrt(maxf(0.0,upper*upper-along*along));
    let elbow=offsetJoint(offsetJoint(root,axis,along),bendPlane(axis,pole),side);
    return Chain{root:root,hinge:elbow,tip:offsetJoint(root,axis,distance)};
}
struct SkinRing {center:Joint,axis:Joint,u:Joint,v:Joint,r:f64,slope:f64}
fn skinPoint(id:i64,frame:SkinRing,c:f64,s:f64){
    let radial=joint(frame.u.x*c+frame.v.x*s,frame.u.y*c+frame.v.y*s,frame.u.z*c+frame.v.z*s);
    let normal=offsetJoint(radial,frame.axis,frame.slope);
    let p=offsetJoint(frame.center,radial,frame.r);
    smoothVertex(id,p.x,p.y,p.z,normal.x,normal.y,normal.z);
}
fn skinBand(id:i64,a:SkinRing,b:SkinRing,n:i64){
    var i:i64=0;var c:f64=1.0;var s:f64=0.0;
    while i<n{
        i+=1;let angle=6.283185307*(i as f64)/(n as f64);let u=cos(angle);let v=sin(angle);
        skinPoint(id,a,c,s);skinPoint(id,a,u,v);skinPoint(id,b,c,s);
        skinPoint(id,b,c,s);skinPoint(id,a,u,v);skinPoint(id,b,u,v);
        c=u;s=v;
    }
}
// Parallel transport across the hinge keeps radial samples registered.
// The blend weights change over the last two rings on either side.
fn skinChain(id:i64,chain:Chain,rootR:f64,midR:f64,endR:f64,upperMass:f64,lowerMass:f64,rows:i64,sides:i64){
    let a=unitJoint(vectorTo(chain.root,chain.hinge));let b=unitJoint(vectorTo(chain.hinge,chain.tip));
    let hinge=unitJoint(offsetJoint(a,b,1.0));let lateral=bendPlane(a,joint(1.0,0.0,0.0));
    let flex=sqrt(maxf(0.0,1.0-jdot(a,b)));
    var prev=SkinRing{center:chain.root,axis:a,u:lateral,v:jcross(a,lateral),r:rootR,slope:0.0};
    var i:i64=1;while i<=rows*2{
        var start=chain.root;var end=chain.hinge;var axis=a;var r=rootR;var q=midR;
        var muscle=upperMass*(1.0+0.23*flex);var f=(i as f64)/(rows as f64);
        if i>rows{start=chain.hinge;end=chain.tip;axis=b;r=midR;q=endR;muscle=lowerMass;f-=1.0;}
        let delta=vectorTo(start,end);let center=offsetJoint(start,delta,f);
        let weight=maxf(0.0,1.0-absf((i-rows) as f64)*0.5);
        let tangent=unitJoint(offsetJoint(axis,vectorTo(axis,hinge),weight));
        let u=bendPlane(tangent,prev.u);let v=jcross(tangent,u);
        let bulge=sin(f*3.141592654);let radius=r+(q-r)*f+muscle*bulge*bulge;
        let slope=(r-q-3.141592654*muscle*sin(f*6.283185307))/maxf(jlength(delta),0.0001);
        let current=SkinRing{center:center,axis:tangent,u:u,v:v,r:radius,slope:slope};
        skinBand(id,prev,current,sides);prev=current;i+=1;
    }
}
// Independent staging ranges allow rigs to be built in any order. The main
// thread appends completed ranges in a stable order before acceleration builds.
struct PoseFrame {x:f64,z:f64,c:f64,s:f64}
struct SkinColor {r:f64,g:f64,b:f64,m:f64}
var poseFrames:PoseFrame[3];var poseColors:SkinColor[3];var poseCounts:i64[3];
var poseData:f32[9216];var poseHeap:i64=0;
fn flushRigRange(id:i64,first:i64,n:i64){
    let src=unsafe_c_bits(unsafe_c_address<c_ptr<f32>>(poseData[0])) as i64;
    memcpy(poseHeap+(id*65536+first)*48,src+id*256*48,n*48);
}
fn rigMaterial(id:i64,r:f64,g:f64,b:f64,m:f64){
    poseColors[id]=SkinColor{r:r,g:g,b:b,m:m};
}
fn smoothVertex(id:i64,x:f64,y:f64,z:f64,nx:f64,ny:f64,nz:f64){
    if id<0{curved(x,y,z,nx,ny,nz);return;}
    let n=poseCounts[..][id];if n>=65536{finish(175);}
    let i=(256*id+n%256)*12;let tr=poseFrames[..][id];let color=poseColors[..][id];
    let inv=1.0/sqrt(nx*nx+ny*ny+nz*nz+0.000000001);
    poseData[i]=(tr.x+tr.c*(x-tr.x)-tr.s*(z-tr.z)) as f32;
    poseData[i+1]=y as f32;poseData[i+2]=(tr.z+tr.s*(x-tr.x)+tr.c*(z-tr.z)) as f32;
    poseData[i+3]=1.0;poseData[i+4]=(color.r*0.86) as f32;
    poseData[i+5]=(color.g*0.86) as f32;poseData[i+6]=(color.b*0.86) as f32;
    poseData[i+7]=((nx*tr.s+nz*tr.c)*inv) as f32;
    poseData[i+8]=((nx*tr.c-nz*tr.s)*inv) as f32;poseData[i+9]=(ny*inv) as f32;
    poseData[i+10]=color.m as f32;poseData[i+11]= -1.0;poseCounts[id]=n+1;
    if n%256==255{flushRigRange(id,n-255,256);}
}
fn appendRig(id:i64){
    flushMesh();
    let n=poseCounts[..][id];
    if countV+dynamicBase+n>1320000 || countV-staticCount+n>450000{finish(11);}
    if n%256!=0{flushRigRange(id,n-n%256,n%256);}
    memcpy(vertexMap+(countV+dynamicBase)*48,poseHeap+65536*48*id,n*48);countV+=n;
}
