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
fn skinPoint(poseData:f32[:],id:i64,frame:SkinRing,c:f64,s:f64){
    let radial=joint(frame.u.x*c+frame.v.x*s,frame.u.y*c+frame.v.y*s,frame.u.z*c+frame.v.z*s);
    let normal=offsetJoint(radial,frame.axis,frame.slope);
    let p=offsetJoint(frame.center,radial,frame.r);
    smoothVertex(poseData,id,p.x,p.y,p.z,normal.x,normal.y,normal.z);
}
fn skinBand(poseData:f32[:],id:i64,a:SkinRing,b:SkinRing,n:i64){
    linkedBand(poseData,id,a,b,n,false);
}
fn linkedBand(poseData:f32[:],id:i64,a:SkinRing,b:SkinRing,n:i64,previous:bool){
    var i:i64=0;var c:f64=1.0;var s:f64=0.0;
    while i<n{
        i+=1;let angle=6.283185307*(i as f64)/(n as f64);let u=cos(angle);let v=sin(angle);
        if reuseCorners && id>=0 && n<=682{
            if previous{copyPoseVertex(poseData,id,6*n-2);copyPoseVertex(poseData,id,6*n-4);}
            else{
                if i==1{skinPoint(poseData,id,a,c,s);}else{copyPoseVertex(poseData,id,2);}
                skinPoint(poseData,id,a,u,v);
            }
            if i==1{skinPoint(poseData,id,b,c,s);}else{copyPoseVertex(poseData,id,3);}
            copyPoseVertex(poseData,id,1);copyPoseVertex(poseData,id,3);skinPoint(poseData,id,b,u,v);
        }else{
            skinPoint(poseData,id,a,c,s);skinPoint(poseData,id,a,u,v);skinPoint(poseData,id,b,c,s);
            skinPoint(poseData,id,b,c,s);skinPoint(poseData,id,a,u,v);skinPoint(poseData,id,b,u,v);
        }
        c=u;s=v;
    }
}
// Parallel transport across the hinge keeps radial samples registered.
// The blend weights change over the last two rings on either side.
fn skinChain(poseData:f32[:],id:i64,chain:Chain,rootR:f64,midR:f64,endR:f64,upperMass:f64,lowerMass:f64,rows:i64,sides:i64){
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
        linkedBand(poseData,id,prev,current,sides,i>1);prev=current;i+=1;
    }
}
// Independent staging ranges allow rigs to be built in any order. The main
// thread appends completed ranges in a stable order before acceleration builds.
struct PoseFrame {x:f64,z:f64,c:f64,s:f64}
struct SkinColor {r:f64,g:f64,b:f64,m:f64}
var poseFrames:PoseFrame[3];var poseColors:SkinColor[3];var poseCounts:i64[48];
var poseStride:i64=16;var reuseCorners:bool=true;
var poseFirst:i64[3];
fn rigMaterial(id:i64,r:f64,g:f64,b:f64,m:f64){
    poseColors[id]=SkinColor{r:r,g:g,b:b,m:m};
}
fn smoothVertex(poseData:f32[:],id:i64,x:f64,y:f64,z:f64,nx:f64,ny:f64,nz:f64){
    posedSurface(poseData,id,x,y,z,nx,ny,nz,-1.0);
}
fn posedSurface(poseData:f32[:],id:i64,x:f64,y:f64,z:f64,nx:f64,ny:f64,nz:f64,tag:f64){
    if id<0{curved(x,y,z,nx,ny,nz);return;}
    let n=poseCounts[..][8+id*poseStride];if n>=65536{finish(175);}
    var i=n*12;if id>=rigWorkers{i=(n%4096)*12;}let tr=poseFrames[..][id];let color=poseColors[..][id];
    let inv=1.0/sqrt(nx*nx+ny*ny+nz*nz+0.000000001);
    poseData[i]=(tr.x+tr.c*(x-tr.x)-tr.s*(z-tr.z)) as f32;
    poseData[i+1]=y as f32;poseData[i+2]=(tr.z+tr.s*(x-tr.x)+tr.c*(z-tr.z)) as f32;
    poseData[i+3]=1.0;poseData[i+4]=(color.r*0.86) as f32;
    poseData[i+5]=(color.g*0.86) as f32;poseData[i+6]=(color.b*0.86) as f32;
    poseData[i+7]=((nx*tr.s+nz*tr.c)*inv) as f32;
    poseData[i+8]=((nx*tr.c-nz*tr.s)*inv) as f32;poseData[i+9]=(ny*inv) as f32;
    poseData[i+10]=color.m as f32;poseData[i+11]=tag as f32;poseCounts[8+id*poseStride]=n+1;
    if i+12==poseData.len && id>=rigWorkers{uploadSerialPose(poseData);}
}
fn reservePose(id:i64){
    let n=poseCounts[..][8+id*poseStride];
    if countV+dynamicBase+n>sceneVertices || countV-staticCount+n>slotVertices{finish(11);}
    poseFirst[id]=countV+dynamicBase;countV+=n;
}
fn uploadPose(id:i64,stream:const f32[:]){
    uploadVertices(vertexMap+poseFirst[..][id]*48,stream[..poseCounts[..][8+id*poseStride]*12]);
}
fn uploadSerialPose(stream:const f32[:]){
    let count=stream.len/12;
    if countV+dynamicBase+count>sceneVertices || countV-staticCount+count>slotVertices{finish(11);}
    uploadVertices(vertexMap+(countV+dynamicBase)*48,stream);countV+=count;
}

// Shortest arc, with zero angular speed and acceleration at both ends.
fn signedTurn(from:f64,to:f64)->f64{return atan2(sin(to-from),cos(to-from));}
fn settleCurve(progress:f64)->f64{
    let t=clamp(progress,0.0,1.0);return t*t*t*(10.0+t*(6.0*t-15.0));
}
fn ballisticSpeed(rise:f64,duration:f64)->f64{
    return rise/duration+4.905*duration;
}
fn ballisticHeight(origin:f64,speed:f64,elapsed:f64)->f64{
    return origin+elapsed*(speed-4.905*elapsed);
}
struct VaneRing {shaft:Joint,left:Joint,right:Joint,t:f64,v:f64}
// Sweep a continuous normal frame along a three-rail ribbon. Use the same
// frame on both copies of a seam and a one-sided tangent at either end.
struct RibbonFrame {center:Joint,left:Joint,right:Joint}
fn ribbonFrame(prev:VaneRing,ring:VaneRing,next:VaneRing)->RibbonFrame{
    let across=vectorTo(ring.left,ring.right);
    var tangent=vectorTo(prev.shaft,next.shaft);
    if roundTips{tangent=ribbonAxis(prev.shaft,ring.shaft,next.shaft);}
    let center=unitJoint(jcross(tangent,across));
    var leftAxis=vectorTo(prev.left,next.left);
    var rightAxis=vectorTo(prev.right,next.right);
    if roundTips{
        leftAxis=ribbonAxis(prev.left,ring.left,next.left);
        rightAxis=ribbonAxis(prev.right,ring.right,next.right);
    }
    let a=unitJoint(jcross(leftAxis,vectorTo(ring.left,ring.shaft)));
    let b=unitJoint(jcross(rightAxis,vectorTo(ring.shaft,ring.right)));
    let left=unitJoint(offsetJoint(center,a,1.52));
    let right=unitJoint(offsetJoint(center,b,1.52));
    return RibbonFrame{center:center,left:left,right:right};
}
// The three U coordinates are discrete. Store V within a separate interval
// for each rail. Negative W is restored to one before any transformation.
var smoothVanes:bool=false;
fn railCode(u:f64,v:f64)->f64{return -(2.0*(u+2.0)+v);}

// The serial page stays resident until overwritten. A short backward
// reference can cross the upload boundary while retaining the same order.
fn copyPoseVertex(stream:f32[:],id:i64,back:i64){
    let slotIndex=8+id*poseStride;
    let n=poseCounts[..][slotIndex];
    if n>=65536 || back<=0 || back>n || back>=4096{finish(175);}
    var dst=n;var src=n-back;
    if id>=rigWorkers{dst=dst%4096;src=src%4096;}
    let i=dst*12;let k=src*12;
    stream[i]=stream[k];stream[i+1]=stream[k+1];stream[i+2]=stream[k+2];stream[i+3]=stream[k+3];
    stream[i+4]=stream[k+4];stream[i+5]=stream[k+5];stream[i+6]=stream[k+6];stream[i+7]=stream[k+7];
    stream[i+8]=stream[k+8];stream[i+9]=stream[k+9];stream[i+10]=stream[k+10];stream[i+11]=stream[k+11];
    poseCounts[slotIndex]=n+1;
    if i+12==stream.len && id>=rigWorkers{uploadSerialPose(stream);}
}

// A single curved patch partitions the opening and both lids. The free
// edges share their coordinates with the cornea at every blink phase.
var continuousEyes:bool=true;
// Workers own one flag each. The submitting thread collects them only
// after the upload fences, never during parallel mesh construction.
var poseEyes:bool[3];
fn collectEyeMaterials(){
    var i:i64=0;while i<poseEyes.len{
        if poseEyes[..][i]{frameEyes=true;}poseEyes[i]=false;i+=1;
    }
}
struct EyePatch {center:Joint,width:f64,height:f64,depth:f64,tilt:f64,sweep:f64}
fn eyeLevel(row:i64,steps:i64,closure:f64)->f64{
    let low= -0.18-0.60*(1.0-closure);let high= -0.18+1.04*(1.0-closure);
    if row<4{return -1.2+(low+1.16)*(row as f64)/3.0;}
    if row==4{return low;}
    if row==4+steps{return high;}
    if row>4+steps{return high+0.04+(1.16-high)*((row-5-steps) as f64)/3.0;}
    return low+(high-low)*((row-4) as f64)/(steps as f64);
}
fn eyePosition(e:EyePatch,u:f64,v:f64)->Joint{
    let x=e.width*u;
    let dome=sqrt(maxf(0.0,1.0-u*u-0.68*v*v));
    return joint(e.center.x+x,e.center.y+e.height*v+e.tilt*x,e.center.z+e.sweep*x-e.depth*dome);
}
fn eyeNormal(e:EyePatch,u:f64,v:f64)->Joint{
    let z= -sqrt(maxf(0.0,1.0-u*u-0.68*v*v));let y=e.depth*0.68*v/e.height;
    return joint(e.depth*u/e.width-e.tilt*y-e.sweep*z,y,z);
}
fn eyeVertex(stream:f32[:],id:i64,e:EyePatch,u:f64,v:f64,look:Joint,exposed:bool,rim:bool){
    let p=eyePosition(e,u,v);let n=eyeNormal(e,u,v);
    var tag:f64= -1.0;
    if exposed{
        let a=u-look.x;let b=v+e.tilt*u*e.width/e.height-look.y;
        let r=a*a*5.41+b*b*2.52;
        var pigment=0.21;if r<1.0{pigment=0.59;}if r<0.24{pigment=0.032;}
        // Keep the response in the existing wet-film and smooth-normal
        // intervals. Secondary hits use the coarse per-vertex pigment.
        rigMaterial(id,pigment*0.45,pigment*0.91,pigment,-0.431+0.009*b);
        tag= -1.32+0.044*a;
    }else if rim{rigMaterial(id,0.397,0.291,0.333,-0.61);}
    else{rigMaterial(id,0.661,0.692,0.714,-0.61);}
    posedSurface(stream,id,p.x,p.y,p.z,n.x,n.y,n.z,tag);
}
fn eyePatch(stream:f32[:],id:i64,e:EyePatch,look:Joint,blink:f64,cols:i64,steps:i64){
    let closed=clamp(blink,0.0,1.0);
    if closed<1.0 && id>=0{poseEyes[id]=true;}
    var row:i64=0;while row<steps+8{
        let exposed=row>=4 && row<4+steps;
        if exposed && closed>=1.0{row+=1;continue;}
        let rim=row==3 || row==4+steps;
        let low=eyeLevel(row,steps,closed);let high=eyeLevel(row+1,steps,closed);
        var i:i64=0;var u:f64= -1.0;var a=0.0;
        while i<cols{
            let angle=3.141592653589793*((i+1) as f64)/(cols as f64);
            let w= -cos(angle);let b=sin(angle);
            if i>0{
                if reuseCorners{copyPoseVertex(stream,id,3);copyPoseVertex(stream,id,2);}
                else{
                    eyeVertex(stream,id,e,u,a*low,look,exposed,rim);
                    eyeVertex(stream,id,e,u,a*high,look,exposed,rim);
                }
                eyeVertex(stream,id,e,w,b*low,look,exposed,rim);
            }
            if i+1<cols{
                if reuseCorners && i>0{copyPoseVertex(stream,id,1);copyPoseVertex(stream,id,3);}
                else{
                    eyeVertex(stream,id,e,w,b*low,look,exposed,rim);
                    eyeVertex(stream,id,e,u,a*high,look,exposed,rim);
                }
                eyeVertex(stream,id,e,w,b*high,look,exposed,rim);
            }
            u=w;a=b;i+=1;
        }
        row+=1;
    }
}

// Redistribute fixed-budget ribbon samples toward both ends. The
// cubic keeps a positive derivative at the poles and through the middle.
var roundTips:bool=true;
fn ribbonStation(u:f64)->f64{return u+0.72*u*(1.0-u)*(2.0*u-1.0);}
// Close a square-root width profile against its axis. If the width
// near the end is k*sqrt(gap), a fixed cap slope requires gap ~ (k/L)^2.
fn ribbonCapGap(widthScale:f64,tangent:Joint,lastStep:f64)->f64{
    let ratio=widthScale*0.8;
    return clamp(ratio*ratio/maxf(0.00000001,jdot(tangent,tangent)),0.0005,lastStep*0.29);
}
// Bisect adjacent unit tangents so the long interval does not dominate
// the normal at a closely sampled shoulder. Coincident ends are one-sided.
fn ribbonAxis(a:Joint,b:Joint,c:Joint)->Joint{
    return offsetJoint(unitJoint(vectorTo(a,b)),unitJoint(vectorTo(b,c)),1.0);
}

// Average unresolved scallops instead of sampling their peaks by chance.
// A half-wave rectified sine has mean 1/pi. Fade toward that mean before
// adjacent vertices are separated by half a period.
fn ribbonScallop(sample:f64,phaseStep:f64)->f64{
    let t=clamp(phaseStep/3.141592653589793,0.0,1.0);
    let fade=t*t*(3.0-2.0*t);
    return sample+(0.3183098861837907-sample)*fade;
}

// For the envelope sqrt(t*(1-t)), the leading relative chord deficit
// averaged over an interval is h^2/(48*t^2*(1-t)^2). Bound the correction
// near the poles where the second-order expansion becomes inaccurate.
fn ribbonWidthGain(t:f64,before:f64,after:f64)->f64{
    if t<=0.0 || t>=1.0{return 1.0;}
    let bow=t*(1.0-t);
    return 1.0+minf(0.13,(t-before)*(after-t)/(48.0*bow*bow));
}
