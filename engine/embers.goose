// Fixed slots hold launch conditions. Evaluate in world space so turning
// or moving a source cannot pull previously released particles along.
struct Ember {
    origin:Joint,initial:Joint,air:Joint,
    birth:f64,life:f64,drag:f64,radius:f64
}
struct EmberPose {p:Joint,v:Joint,heat:f64}

// [3/3] Pade approximation of exp(-x/4), squared twice. The supported
// lifetime and drag keep x below 6, including the last visible sample.
fn dragDecay(x:f64)->f64{
    let t=x*0.25;let even=120.0+12.0*t*t;let odd=t*(60.0+t*t);
    let r=(even-odd)/(even+odd);
    return r*r*r*r;
}
fn emberPose(e:Ember,time:f64)->EmberPose{
    let age=clamp(time-e.birth,0.0,e.life);
    let terminal=joint(e.air.x,e.air.y-9.81/e.drag,e.air.z);
    let delta=vectorTo(terminal,e.initial);
    let damping=dragDecay(age*e.drag);
    let position=offsetJoint(offsetJoint(e.origin,terminal,age),delta,(1.0-damping)/e.drag);
    let velocity=offsetJoint(terminal,delta,damping);
    let remaining=1.0-age/e.life;
    return EmberPose{p:position,v:velocity,heat:remaining*(1.71-0.71*remaining)};
}
fn launchEmber(p:Plume,speed:Joint,seed:f64,birth:f64)->Ember{
    let a=seed*2.399963;let c=cos(a);let s=sin(a);
    let lift=0.16+0.38*noise(seed,1.3);
    let cross=p.r*(0.14+0.49*noise(seed,8.7));
    let root=joint(p.x+lift*p.b+c*cross,p.y+lift*p.h,p.z+lift*p.drift+s*cross);
    let spread=0.45+1.24*noise(seed,9.1);
    let launch=joint(c*spread,2.4+2.6*noise(seed,0.71),s*spread);
    let invHeight=1.0/maxf(0.15,p.h);
    let air=joint(p.b*invHeight*1.72+0.23*c,3.8+1.48*noise(seed,3.1),p.drift*invHeight*1.72+0.23*s);
    return Ember{origin:root,initial:offsetJoint(launch,speed,0.53),air:air,birth:birth,
        life:0.51+0.91*noise(seed,2.9),drag:1.75+2.11*noise(seed,5.2),radius:0.004+0.009*noise(seed,0.51)};
}
fn emberFace(a:Joint,b:Joint,c:Joint,light:f64){
    point(a.x,a.y,a.z,0.0,0.0,light);
    point(b.x,b.y,b.z,0.0,0.0,1.0);
    point(c.x,c.y,c.z,0.0,0.0,1.0);
}
// Only the instantaneous solid belongs in the acceleration structures.
var shutterTrails:bool=true;
fn drawEmber(e:Ember,time:f64){
    let sample=emberPose(e,time);let heat=sample.heat;
    let r=e.radius*(0.37+0.63*heat);
    let velocity=sample.v;
    var axis=joint(0.0,1.0,0.0);
    if jdot(velocity,velocity)>0.000001{axis=unitJoint(velocity);}
    var pole=joint(1.0,0.0,0.0);if absf(axis.x)>0.85{pole=joint(0.0,1.0,0.0);}
    let side=unitJoint(jcross(axis,pole));let up=jcross(axis,side);
    var center=sample.p;var width=r;var reach=r*1.9+0.012*jlength(velocity);var rear=0.14;
    if shutterTrails{
        center=offsetJoint(sample.p,axis,r/3.0);width=r*0.94280904158;reach=r;rear=1.0;
    }
    let tip=offsetJoint(center,side,width);
    let mid=offsetJoint(center,side,-0.5*width);
    let a=offsetJoint(mid,up,width*0.8660254);let b=offsetJoint(mid,up,-width*0.8660254);
    let tail=offsetJoint(sample.p,axis,-reach);
    luminous(heat*4.74,heat*heat*1.67,heat*heat*heat*0.32);
    emberFace(tail,a,b,rear);emberFace(tail,b,tip,rear);
    emberFace(tail,tip,a,rear);emberFace(tip,b,a,1.0);
    standardSurface();
}

// Integrate a moving luminous disk during a finite shutter interval.
// The strip follows world depth, including motion toward the observer.
const shutterTime:f64=0.012;
fn streakPoint(p:Joint,side:Joint,u:f64,v:f64){
    let vertex=offsetJoint(p,side,u);
    point(vertex.x,vertex.y,vertex.z,u,v,1.0);
}
fn exposureStrip(eye:Joint,start:Joint,end:Joint,radius:f64,color:Joint,fraction:f64){
    if radius<=0.0 || fraction<=0.0{return;}
    let view=unitJoint(vectorTo(eye,end));let delta=vectorTo(start,end);
    let cross=jcross(view,delta);let length=jlength(cross);
    if length<0.000001{return;}
    let side=offsetJoint(joint(0.0,0.0,0.0),cross,radius/length);
    let along=jcross(side,view);
    let a=offsetJoint(start,along,-1.0);let b=offsetJoint(end,along,1.0);
    let span=length/radius;
    // Fade the exposure contribution into the solid core at rest.
    let gain=fraction*minf(1.0,span*0.5);
    material(color.x*gain,color.y*gain,color.z*gain,span);
    let mode=surfaceMode;let scaleUV=density;surfaceMode=6.0;density=1.0;
    streakPoint(a,side,-1.0,-1.0);streakPoint(a,side,1.0,-1.0);streakPoint(b,side,-1.0,span+1.0);
    streakPoint(b,side,-1.0,span+1.0);streakPoint(a,side,1.0,-1.0);streakPoint(b,side,1.0,span+1.0);
    surfaceMode=mode;density=scaleUV;
}
fn emberExposure(e:Ember,time:f64,eye:Joint){
    let exposure=clamp(time-e.birth,0.0,shutterTime);
    let head=emberPose(e,time);let heat=head.heat;
    if heat<=0.0 || exposure<=0.0{return;}
    let tail=emberPose(e,time-exposure);
    let color=joint(heat*4.74,heat*heat*1.67,heat*heat*heat*0.32);
    exposureStrip(eye,tail.p,head.p,e.radius*(0.37+0.63*heat),color,exposure/shutterTime);
}
// At each transverse coordinate, clip the disk chord against the actual
// travel interval. Zero alpha adds radiance without darkening indirect light.
fn exposureBranch(extra:i64){
    let active=fresh();let next=fresh();let trail=above(component(22,3),5.9);
    op(3,247);word(next);word(0);op(4,250);word(trail);word(active);word(next);op(2,248);word(active);
    let u=component(22,0);let v=component(22,1);let length=component(22,2);
    let inverseLength=divf(lit(1.0),ext2(40,lit(0.000001),length));
    let core=exposureChord(sq(u),v,length,inverseLength,0.62);
    let halo=exposureChord(sq(u),v,length,inverseLength,1.0);
    let rgb=times3(unpackRay(21),plus(scale(core,1.32),scale(halo,0.19)));
    save4(13,vector(rgb.x,rgb.y,rgb.z,lit(0.0)));
    if extra==1{save4(3100,vector(lit(0.0),lit(0.0),lit(0.0),lit(0.0)));}
    op(1,253);op(2,248);word(next);
}

// Integrate the normalized shutter weight 0.2 + 1.6 t over the clipped
// chord. The mean of a linear function is its value at the midpoint.
fn exposureChord(u2:i64,v:i64,length:i64,inverseLength:i64,radius:f64)->i64{
    let half=ext(31,sat(subf(lit(radius*radius),u2)));
    let lo=ext2(40,lit(0.0),subf(v,half));let hi=ext2(37,length,plus(v,half));
    let coverage=sat(mulf(subf(hi,lo),inverseLength));
    return mulf(coverage,plus(lit(0.2),scale(mulf(plus(lo,hi),inverseLength),0.8)));
}
