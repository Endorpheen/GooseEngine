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
// Close a tapered tetrahedron around the instantaneous velocity. Its tail
// approximates the travel during a short shutter interval.
fn drawEmber(e:Ember,time:f64){
    let sample=emberPose(e,time);let heat=sample.heat;
    let r=e.radius*(0.37+0.63*heat);
    let velocity=sample.v;
    var axis=joint(0.0,1.0,0.0);
    if jdot(velocity,velocity)>0.000001{axis=unitJoint(velocity);}
    var pole=joint(1.0,0.0,0.0);if absf(axis.x)>0.85{pole=joint(0.0,1.0,0.0);}
    let side=unitJoint(jcross(axis,pole));let up=jcross(axis,side);
    let tip=offsetJoint(sample.p,side,r);
    let mid=offsetJoint(sample.p,side,-0.5*r);
    let a=offsetJoint(mid,up,r*0.8660254);let b=offsetJoint(mid,up,-r*0.8660254);
    let tail=offsetJoint(sample.p,axis,-(r*1.9+0.012*jlength(velocity)));
    luminous(heat*4.74,heat*heat*1.67,heat*heat*heat*0.32);
    emberFace(tail,a,b,0.14);emberFace(tail,b,tip,0.14);
    emberFace(tail,tip,a,0.14);emberFace(tip,b,a,1.0);
    standardSurface();
}
