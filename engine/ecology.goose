// Fixed tiles are evaluated in world coordinates. Neighboring tiles share
// their boundary samples, including for negative integer coordinates.
var natureKind:i64=0;var seasonOverride:i64= -1;
var autumn:f64=0.0;var snowDepth:f64=0.0;var wetness:f64=0.0;
var leafMass:f64=1.0;var breeze:f64=0.0;var storm:f64=0.0;
var groundShock:f64=0.0;var impactX:f64=0.0;var impactZ:f64=0.0;
fn updateWeather(t:f64){
    var year=t/120.0;if seasonOverride>=0{year=(seasonOverride as f64)/120000.0;}
    let cycle=(year-floor(year))*6.283185307;
    temperature=2.0+16.0*sin(cycle)+2.16*sin(t*0.237);
    if thermalPreview==1{temperature=9.0;}if thermalPreview==2{temperature= -11.0;}
    snowDepth=sat01((-sin(cycle)-0.44)*2.1);
    autumn=sat01((-cos(cycle)-0.27)*1.44);
    leafMass=0.12+0.88*sat01(0.58+0.67*sin(cycle)+0.26*cos(cycle));
    storm=sat01(0.35+0.39*sin(t*0.179+1.63)+0.27*sin(0.331*t));
    if forcedStorm{storm=1.0;}
    if forcedRain{temperature=9.0;storm=1.0;snowDepth=0.0;}
    if thermalPreview!=0{snowDepth=0.0;storm=0.0;}
    wetness=storm*(1.0-snowDepth);
    breeze=(0.24+0.62*storm)*(0.58+0.42*sin(t*1.17));
    settleSnow(t);
    if forcedStorm{breeze=1.37+0.32*cos(t*2.9);}
}
// The culling envelope and both terrain evaluators share these amplitudes.
const reliefA:f64=3.11;const reliefB:f64=1.82;const reliefC:f64=0.43;const reliefD:f64=0.197;
fn baseLandscape(x:f64,z:f64)->f64{
    return reliefA*sin(x*0.056+z*0.028)+reliefB*cos(z*0.092-x*0.023)+reliefC*sin(x*0.221+z*0.148)+reliefD*cos(z*0.327+x*0.192);
}
fn groundHeight(x:f64,z:f64)->f64{
    var result=baseLandscape(x,z)*clamp((z-60.0)/23.0,0.0,1.0);
    result=basinHeight(x,z,result);
    if snowDepth>0.0{
        var i:i64=0;var sink:f64=0.0;while i<64{
            let p=prints[..][i];let dx=x-p.x;let dz=z-p.z;let a=sat01(1.0-0.22*(dx*dx+dz*dz));
            sink=maxf(sink,p.depth*a*a);i+=1;
        }
        result-=sink;
    }
    return result;
}
fn terrainGraph(x:i64,z:i64)->i64{
    let a=scale(ext(13,plus(scale(x,0.056),scale(z,0.028))),reliefA);
    let b=scale(ext(14,subf(scale(z,0.092),scale(x,0.023))),reliefB);
    let c=scale(ext(13,plus(scale(x,0.221),scale(z,0.148))),reliefC);
    let d=scale(ext(14,plus(scale(z,0.327),scale(x,0.192))),reliefD);
    return mulf(plus(plus(a,b),plus(c,d)),sat(scale(subf(z,lit(60.0)),1.0/23.0)));
}
fn gustAt(x:f64,z:f64,t:f64)->f64{
    let dx=x-impactX;let dz=z-impactZ;
    let dist=sqrt(dx*dx+dz*dz);
    let impulse=groundShock*(1.0-sat01(dist/15.0))*sin(t*16.0-dist*0.7);
    return impulse+breeze*sin(t*2.7+0.49*x+0.24*z)+0.17*cos(t*4.83+0.73*z);
}
fn plantPosition(i:i64,j:i64)->Joint{
    let a=i as f64;let b=j as f64;
    let x=(a+0.13+0.74*noise(a+1.72,b))*9.0;
    let z=(b+0.13+0.74*noise(a,b+9.81))*9.0;
    return joint(x,groundHeight(x,z),z);
}
fn openTrail(x:f64,z:f64)->bool{
    let center=64.0+4.0*sin((z-60.0)*0.073);
    return z<63.1 || absf(x-center)<3.71 || (absf(z-104.5)<7.3 && absf(x-64.0)<8.0);
}
fn trunkHit(x:f64,z:f64,r:f64)->bool{
    let a=floor(x/9.0) as i64;let b=floor(z/9.0) as i64;
    var j=b-1;while j<=b+1{
        var i=a-1;while i<=a+1{
            let p=plantPosition(i,j);i+=1;
            let u=p.x-x;let v=p.z-z;
            if u*u+v*v<(r+0.42)*(r+0.42) && !openTrail(p.x,p.z){return true;}
        }
        j+=1;
    }
    return false;
}
fn woodlandCollision(x:f64,y:f64,z:f64,r:f64)->bool{
    if z>1060.0 || x< -436.0 || x>564.0{return true;}
    if z<61.0 && absf(x-64.0)>3.2{return true;}
    return y<groundHeight(x,z)+13.0 && trunkHit(x,z,r);
}
fn outdoorsVisible()->bool{
    if eyeZ>60.0{return true;}
    if eyeZ<49.0 || eyeX<43.0 || eyeX>85.0{return false;}
    return (visibleRooms(4)&1024)!=0;
}
fn outdoorSky(){
    if !outdoorsVisible(){return;}
    let c=cos(yaw);let s=sin(yaw);let u=sin(pitch);let v=cos(pitch);
    let x=eyeX+238.0*s*v;let y=eyeY+238.0*u;let z=eyeZ+238.0*c*v;
    surfaceMode= -3.38;material(0.34,0.53,0.79,0.04);
    let span=238.0*(width as f64)/(height as f64);
    face(x-c*span+u*s*220.0,y-v*220.0,z+s*span+u*c*220.0,c*span*2.0,0.0,-s*span*2.0,-440.0*u*s,440.0*v,-440.0*u*c,1.0);
    surfaceMode=0.0;
}
fn particles(t:f64){
    if snowDepth>0.2 || autumn<=0.38{return;}
    var count:i64=780;if forcedStorm{count=2750;}
    var i:i64=0;while i<count{
        let f=i as f64;let angle=f*2.399963;
        let leaf=autumn>0.38 && i%4==0;
        var fall=12.5;if leaf{fall=1.49+noise(f,0.49)*1.16;}
        let wind=sin(angle+t*2.1)+breeze*1.22+10.0*((t*0.17+noise(f,4.87))-floor(t*0.17+noise(f,4.87))-0.5);
        let x=eyeX+sin(angle)*16.0*noise(f,2.14)+wind;
        let z=eyeZ+cos(angle)*16.0*noise(f,2.14)+0.46*wind;
        let h=18.0*noise(f,1.44)-t*fall;
        let y=eyeY+h-18.0*floor(h/18.0)-6.0;
        if y>groundHeight(x,z) && z>60.0 && leaf{
            var r:f64=0.006;var d:f64=0.23;material(0.54,0.69,0.772,0.16);
            if leaf{r=0.061;d=0.137;material(0.96,0.312+noise(f,3.54)*0.24,0.047,0.091);}
            meshTriangle(x-r,y,z,x+r,y,z+r,x-r*wind,y+d,z-r);
        }
        i+=1;
    }
}
struct Track {x:f64,z:f64,depth:f64}
var prints:Track[64];var printSlot:i64=0;
fn pressGround(x:f64,z:f64,force:f64){
    prints[printSlot]=Track{x:x,z:z,depth:0.41*force*snowDepth};
    printSlot=(printSlot+1)%64;
}
fn packTracks(x:f64,z:f64){
    var i:i64=0;var used:i64=0;while used<16 && i<64{
        let tr=prints[..][(printSlot+63-i)%64];i+=1;
        if tr.depth<=0.0 || absf(tr.x-x)>18.2 || absf(tr.z-z)>18.2{continue;}
        used+=1;
        transforms[used]=Transform{u:joint(0.0,tr.x,0.0),v:joint(0.0,tr.z,0.0),w:joint(0.0,tr.depth,0.0),p:joint(0.0,0.0,0.0)};
    }
    let zero=joint(0.0,0.0,0.0);while used<16{used+=1;transforms[used]=Transform{u:zero,v:zero,w:zero,p:zero};}
}
fn compactSoil(palette:i64,x:i64,z:i64,enabled:i64)->i64{
    let end=fresh();let skip=fresh();pathBranch(enabled,end,skip);
    var amount=lit(0.0);var i:i64=0;while i<16{
        let tr=atVertex(integerOp(128,palette,asIndex(lit((5+3*i) as f64))));
        let r=plus(sq(subf(x,component(tr,0))),sq(subf(z,component(tr,1))));
        amount=ext2(40,amount,mulf(component(tr,2),sq(sat(inv(scale(r,0.22))))));i+=1;
    }
    return pathMerge(gray(amount),gray(lit(0.0)),end,skip).x;
}

// A folded blade with a curved midrib, rolled edges and shared end points.
struct BladeProfile {root:Joint,along:Joint,across:Joint,arch:f64,twist:f64}
fn bladeSection(b:BladeProfile,t:f64,side:f64){
    let curve=4.0*t*(1.0-t);
    let extent=side*curve*(1.29-0.58*t);
    let p=offsetJoint(offsetJoint(b.root,b.along,t),b.across,extent);
    let curl=b.twist*extent*(2.0*t-1.0)-absf(extent)*b.arch*0.14;
    point(p.x,p.y+b.arch*curve+curl,p.z,side,t,0.65+0.34*t-0.08*absf(extent));
}
fn foldedBlade(b:BladeProfile,steps:i64){
    var i:i64=0;while i<steps{
        let u=(i as f64)/(steps as f64);let v=((i+1) as f64)/(steps as f64);
        var side:f64= -1.0;while side<=1.0{
            if i!=0{bladeSection(b,u,side);bladeSection(b,u,0.0);bladeSection(b,v,0.0);}
            if i+1<steps{bladeSection(b,u,side);bladeSection(b,v,0.0);bladeSection(b,v,side);}
            side+=2.0;
        }
        i+=1;
    }
}
// The stalk and each pair of pinnae meet on the same centre line.
fn fernFrond(a:f64,length:f64,rise:f64){
    let c=cos(a);let s=sin(a);
    var j:i64=0;while j<12{
        let f=(j as f64)/12.0;let u=f+1.0/12.0;
        let x=f*length*c;let z=f*length*s;let y=f*(rise+1.02-1.02*f)-0.02;
        let q=u*(rise+1.02-1.02*u)-0.02;
        let px=u*length*c;let pz=u*length*s;
        let w=0.012-0.008*f;let r=0.012-0.008*u;
        meshTriangle(x-s*w,y,z+c*w,x+s*w,y,z-c*w,px-s*r,q,pz+c*r);
        meshTriangle(px-s*r,q,pz+c*r,x+s*w,y,z-c*w,px+s*r,q,pz-c*r);
        if j>1{
            var side:f64= -1.0;while side<=1.0{
                let d=length*0.268*(1.0-f*f)*side;
                let tip=joint(x-s*d+c*absf(d)*0.52,y+0.032+0.11*absf(d),z+c*d+s*absf(d)*0.52);
                let ridge=joint(x-s*d*0.53+c*0.062,y+0.047,z+c*d*0.53+s*0.062);
                point(x,y,z,-1.0,0.0,0.61);point(px,q,pz,1.0,0.0,0.77);
                point(ridge.x,ridge.y,ridge.z,1.0,0.53,0.85);
                point(x,y,z,-1.0,0.0,0.61);point(ridge.x,ridge.y,ridge.z,1.0,0.53,0.85);
                point(tip.x,tip.y,tip.z,0.0,1.0,1.0);
                side+=2.0;
            }
        }
        j+=1;
    }
}
fn grassRibbon(root:Joint,side:Joint,span:Joint){
    let a=offsetJoint(root,side,1.0);let b=offsetJoint(root,side,-1.0);
    let mid=offsetJoint(root,joint(span.x*0.24,span.y*0.81,span.z*0.24),1.0);
    let c=offsetJoint(mid,side,0.62);let d=offsetJoint(mid,side,-0.62);
    let tip=offsetJoint(root,span,1.0);
    point(a.x,a.y,a.z,-1.0,0.0,0.41);point(b.x,b.y,b.z,1.0,0.0,0.41);point(c.x,c.y,c.z,-1.0,0.61,0.84);
    point(c.x,c.y,c.z,-1.0,0.61,0.84);point(b.x,b.y,b.z,1.0,0.0,0.41);point(d.x,d.y,d.z,1.0,0.61,0.84);
    point(c.x,c.y,c.z,-1.0,0.61,0.84);point(d.x,d.y,d.z,1.0,0.61,0.84);point(tip.x,tip.y,tip.z,0.0,1.0,1.0);
}
