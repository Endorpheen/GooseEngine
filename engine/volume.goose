// Proxy attributes describe the volume independently of its clipped geometry.
fn volumeQuad(x:f64,y:f64,z:f64,dx:f64,dy:f64,dz:f64,a:f64,b:f64,c:f64,r:f64,h:f64){
    point(x,y,z,r,h,1.0);point(x+dx,y+dy,z+dz,r,h,1.0);point(x+a,y+b,z+c,r,h,1.0);
    point(x+a,y+b,z+c,r,h,1.0);point(x+dx,y+dy,z+dz,r,h,1.0);point(x+dx+a,y+dy+b,z+dz+c,r,h,1.0);
}
fn emitFlame(x:f64,y:f64,z:f64,r:f64,h:f64,bend:f64,smoke:bool){
    surfaceMode=3.0;if smoke{surfaceMode=3.5;}density=1.0;
    let mid=x+bend*0.5;let w=r+absf(bend)*0.5;
    material(mid,y+0.5*h,z,bend);
    volumeBox(joint(mid-w,y,z-r),joint(mid+w,y+h,z+r),r,h);
    density=18.0;surfaceMode=0.0;
}
fn flameSpace(p:Ray,r:i64,h:i64,tilt:i64)->Ray{
    let y=divf(p.y,h);
    return Ray{x:divf(subf(p.x,mulf(tilt,y)),r),y:scale(y,2.0),z:divf(p.z,r)};
}
var volumeRatio:i64=0;
fn loadVolumeLimit(){
    let image=fresh();op(4,61);word(3180);word(image);word(3182);
    let value=fresh();op(5,98);word(4);word(value);word(image);word(3184);
    // z/w = 1 - 0.84 * 0.055 / forwardDistance for scene geometry.
    let depth=divf(lit(0.0462),ext2(40,lit(0.0000001),inv(component(value,0))));
    let entry=diff3(unpackRay(23),unpackRay(pushRow(4)));
    let forward=dp(entry,unpackRay(pushRow(3)));
    volumeRatio=divf(depth,ext2(40,lit(0.00001),forward));
}
fn fireColor()->i64{
    let param=pushRow(4);let time=component(param,3);
    let center=unpackRay(21);let radius=component(22,0);let heightF=component(22,1);let tilt=component(22,2);
    let smoke=above(component(22,3),3.25);
    let origin=unpackRay(param);let entry=unpackRay(23);
    let p=flameSpace(diff3(entry,center),radius,heightF,tilt);
    let offset=flameSpace(diff3(entry,origin),radius,heightF,tilt);
    let d=norm(offset);
    let closest=diff3(p,times3(d,dp(p,d)));
    let chord=inv(dp(closest,closest));let alive=above(chord,0.0);
    let end=fresh();let kill=fresh();op(3,247);word(end);word(0);op(4,250);word(alive);word(end);word(kill);
    op(2,248);word(kill);op(1,252);op(2,248);word(end);
    let length=ext(31,chord);
    let count=3+settings[6]*2;
    let start=ext2(40,scale(length,-1.0),dp(p,d));
    let limit=plus(dp(p,d),mulf(subf(volumeRatio,lit(1.0)),ext(31,dp(offset,offset))));
    let span=ext2(40,lit(0.0),subf(ext2(37,length,limit),start));
    let step=scale(span,1.0/(count as f64));
    let phase=plus(scale(center.x,4.7),scale(center.z,2.35));
    let flow=mulf(time,branchValue(lit(2.48),lit(6.1),smoke));
    let flutter=scale(ext(13,plus(scale(time,11.8),scale(phase,0.32))),0.43);
    var trans=lit(1.0);var redLight=lit(0.0);var greenLight=lit(0.0);var blueLight=lit(0.0);
    var i:i64=0;
    while i<count{
        let position=plus(start,scale(step,(i as f64)+0.5));
        let q=sum3(closest,times3(d,position));
        let v=plus(scale(q.y,0.5),lit(0.5));
        // Warp a rising sheet with intersecting vortices in local flame space.
        let wave=subf(plus(phase,scale(q.y,4.7)),plus(flow,flutter));
        let roll=ext(13,plus(wave,plus(scale(q.z,3.8),scale(q.x,2.1))));
        let swirl=ext(14,plus(scale(wave,1.37),subf(scale(q.x,5.1),scale(q.z,2.9))));
        let x=plus(q.x,mulf(scale(v,0.54),roll));
        let z=plus(q.z,mulf(scale(v,0.39),swirl));
        let radial=plus(sq(x),sq(z));
        let coarse=ext(13,plus(plus(scale(wave,2.1),scale(x,8.0)),plus(scale(z,5.2),scale(swirl,1.75))));
        let fine=ext(14,plus(subf(scale(wave,3.7),scale(x,16.9)),plus(scale(z,11.3),scale(coarse,1.2))));
        let turbulence=plus(scale(coarse,0.24),plus(scale(fine,0.125),scale(roll,0.13)));
        let fuel=sat(subf(plus(sq(inv(v)),turbulence),radial));
        let rim=sat(scale(inv(dp(q,q)),5.6));
        let temperature=sat(plus(scale(fuel,1.53),scale(inv(v),0.11)));
        let ash=mulf(sq(v),sat(plus(subf(lit(0.39),radial),turbulence)));
        let cloud=sat(plus(subf(plus(lit(0.31),scale(v,0.61)),radial),scale(turbulence,1.14)));
        let sootDensity=mulf(mulf(cloud,inv(v)),scale(rim,1.52));
        let density=branchValue(sootDensity,mulf(rim,plus(scale(fuel,5.7),scale(ash,2.3))),smoke);
        let absorption=inv(ext(27,scale(mulf(step,density),-1.0)));
        let weight=mulf(trans,absorption);
        // Scattering from below decays as the rising smoke cools.
        let energy=mulf(weight,branchValue(scale(sq(inv(v)),0.062),temperature,smoke));
        redLight=plus(redLight,plus(scale(weight,0.034),scale(energy,5.65)));
        greenLight=plus(greenLight,plus(scale(weight,0.028),scale(mulf(energy,sq(temperature)),1.92)));
        blueLight=plus(blueLight,plus(scale(weight,0.052),scale(mulf(energy,sq(sq(temperature))),0.28)));
        trans=mulf(trans,inv(absorption));i+=1;
    }
    return vector(redLight,greenLight,blueLight,inv(trans));
}
// A convex proxy needs only the entry faces. When its interior crosses the
// camera clip plane, close the clipped hull with a single convex section.
const volumeNear:f64=0.0465;
fn volumeFan(poly:const Joint[:],count:i64,r:f64,h:f64){
    var i:i64=2;while i<count{
        let a=poly[0];let b=poly[i-1];let c=poly[i];
        point(a.x,a.y,a.z,r,h,1.0);point(b.x,b.y,b.z,r,h,1.0);point(c.x,c.y,c.z,r,h,1.0);i+=1;
    }
}
fn clippedFacet(corners:const Joint[:],dist:const f64[:],cap:f64[:],used:i64,a:i64,b:i64,c:i64,d:i64,front:bool,r:f64,h:f64)->i64{
    var indices:i64[4];indices[0]=a;indices[1]=b;indices[2]=c;indices[3]=d;
    var poly:Joint[6];var count:i64=0;var n=used;var i:i64=0;
    while i<4{
        let u=indices[i];let v=indices[(i+1)%4];
        if dist[u]>=0.0{poly[count]=corners[u];count+=1;}
        if (dist[u]>=0.0)!=(dist[v]>=0.0){
            // Evaluate each shared edge in the same order on both faces.
            var lo=u;var hi=v;if u>v{lo=v;hi=u;}
            let delta=vectorTo(corners[lo],corners[hi]);
            let cut=offsetJoint(corners[lo],delta,dist[lo]/(dist[lo]-dist[hi]));
            poly[count]=cut;count+=1;
            if u<v{cap[3*n]=cut.x;cap[3*n+1]=cut.y;cap[3*n+2]=cut.z;n+=1;}
        }
        i+=1;
    }
    if front{volumeFan(poly[..],count,r,h);}
    return n;
}
fn closeVolume(lo:Joint,hi:Joint,r:f64,h:f64){
    var v:Joint[8];var dist:f64[8];var cuts:f64[36];var cap:Joint[12];var i:i64=0;
    let eye=joint(eyeX,eyeY,eyeZ);
    while i<8{
        var p=lo;
        if (i&1)!=0{p.x=hi.x;}if (i&2)!=0{p.y=hi.y;}if (i&4)!=0{p.z=hi.z;}
        v[i]=p;dist[i]=jdot(vectorTo(eye,p),viewAxes[..][3])-volumeNear;i+=1;
    }
    var n=clippedFacet(v[..],dist[..],cuts[..],0,0,4,6,2,eyeX<lo.x,r,h);
    n=clippedFacet(v[..],dist[..],cuts[..],n,1,3,7,5,eyeX>hi.x,r,h);
    n=clippedFacet(v[..],dist[..],cuts[..],n,0,1,5,4,eyeY<lo.y,r,h);
    n=clippedFacet(v[..],dist[..],cuts[..],n,2,6,7,3,eyeY>hi.y,r,h);
    n=clippedFacet(v[..],dist[..],cuts[..],n,0,2,3,1,eyeZ<lo.z,r,h);
    n=clippedFacet(v[..],dist[..],cuts[..],n,4,5,7,6,eyeZ>hi.z,r,h);
    if n<3{return;}
    var center=joint(0.0,0.0,0.0);i=0;
    while i<n{
        cap[i]=joint(cuts[3*i],cuts[3*i+1],cuts[3*i+2]);
        center=offsetJoint(center,cap[i],1.0/(n as f64));i+=1;
    }
    var angles:f64[12];i=0;
    while i<n{
        let p=cap[i];let q=vectorTo(center,p);
        let angle=atan2(jdot(q,viewAxes[..][1]),jdot(q,viewAxes[..][0]));
        var j=i;while j>0 && angles[j-1]>angle{
            angles[j]=angles[j-1];cap[j]=cap[j-1];j-=1;
        }
        angles[j]=angle;cap[j]=p;i+=1;
    }
    volumeFan(cap[..],n,r,h);
}
fn volumeBox(lo:Joint,hi:Joint,r:f64,h:f64){
    let dx=hi.x-lo.x;let dy=hi.y-lo.y;let dz=hi.z-lo.z;
    if dx<=0.0 || dy<=0.0 || dz<=0.0{return;}
    let aspect=(width as f64)/maxf(1.0,height as f64);
    let margin=volumeNear*sqrt(1.0+(aspect*aspect+1.0)/(1.48*1.48))+0.001;
    if eyeX>=lo.x-margin && eyeX<=hi.x+margin && eyeY>=lo.y-margin && eyeY<=hi.y+margin && eyeZ>=lo.z-margin && eyeZ<=hi.z+margin{
        closeVolume(lo,hi,r,h);return;
    }
    if eyeX<lo.x || eyeX>hi.x{
        var x=lo.x;if eyeX>hi.x{x=hi.x;}
        volumeQuad(x,lo.y,lo.z,0.0,dy,0.0,0.0,0.0,dz,r,h);
    }
    if eyeY<lo.y || eyeY>hi.y{
        var y=lo.y;if eyeY>hi.y{y=hi.y;}
        volumeQuad(lo.x,y,lo.z,dx,0.0,0.0,0.0,0.0,dz,r,h);
    }
    if eyeZ<lo.z || eyeZ>hi.z{
        var z=lo.z;if eyeZ>hi.z{z=hi.z;}
        volumeQuad(lo.x,lo.y,z,dx,0.0,0.0,0.0,dy,0.0,r,h);
    }
}
