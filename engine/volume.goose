struct Plume {x:f64,y:f64,z:f64,r:f64,h:f64,b:f64,smoke:bool,seed:f64,drift:f64}
struct FlameLight {center:Joint,power:f64}
// Collapse a compact group into one shadowed source. The bright lower
// third supplies the centroid and projected area estimates radiant power.
fn flameLight(group:const Plume[:],time:f64)->FlameLight{
    var center=joint(0.0,0.0,0.0);var total:f64=0.0;var i:i64=0;
    while i<group.len{
        let p=group[i];i+=1;
        if p.smoke || p.h<=0.0 || p.r<=0.0{continue;}
        let phase=p.seed+time*6.1;
        let flux=p.r*p.h*(1.0+0.18*sin(phase)+0.085*sin(phase*1.73));
        let hot=joint(p.x+0.31*p.b,p.y+0.31*p.h,p.z+0.31*p.drift);
        center=offsetJoint(center,hot,flux);total+=flux;
    }
    if total>0.0{center=joint(center.x/total,center.y/total,center.z/total);}
    return FlameLight{center:center,power:total};
}
// Relative air velocity moves the hot gas away from its moving source.
// A discontinuity resets history instead of stretching fire across a cut.
struct PlumeMotion {position:Joint,velocity:Joint,clock:f64,ready:bool}
fn followSource(old:PlumeMotion,p:Joint,t:f64)->PlumeMotion{
    let dt=t-old.clock;let delta=vectorTo(old.position,p);
    var speed=joint(0.0,0.0,0.0);
    if old.ready && dt>0.00001 && dt<=0.125 && jdot(delta,delta)<1.0{
        let response=dt/(dt+0.056);
        let measured=joint(delta.x/dt,delta.y/dt,delta.z/dt);
        speed=offsetJoint(old.velocity,vectorTo(old.velocity,measured),response);
    }
    return PlumeMotion{position:p,velocity:speed,clock:t,ready:true};
}
fn plumeDrift(source:Joint,air:Joint,h:f64)->Joint{
    let relative=vectorTo(source,air);
    let lateral=relative.x*relative.x+relative.z*relative.z;
    let lag=h*0.19/sqrt(1.0+0.087*lateral);
    return joint(lag*relative.x,h*clamp(1.0+relative.y*0.079,0.59,1.37),lag*relative.z);
}
// Proxy attributes describe the volume independently of its clipped geometry.
var plumeZ:f64=0.0;
// The inverse shear maps the ellipsoid to a unit sphere. Its tangent cone
// intersects the support plane nearest the eye in a disk of radius
// (d-1)/sqrt(d*d-1). A circumscribed dodecagon covers the disk. Its plane
// precedes every visible chord, so opaque depth can reject it conservatively.
var tightPlumes:bool=true;var earlyVolumes:bool=true;
var plumeCaps:i64=0;
fn plumeWorld(center:Joint,axis:Joint,r:f64,p:Joint)->Joint{
    return joint(center.x+0.5*axis.x*p.y+r*p.x,center.y+0.5*axis.y*p.y,center.z+0.5*axis.z*p.y+r*p.z);
}
fn plumeCap(center:Joint,axis:Joint,r:f64)->bool{
    let eye=joint(eyeX,eyeY,eyeZ);
    let rel=vectorTo(center,eye);let f=rel.y/axis.y;
    let local=joint((rel.x-f*axis.x)/r,2.0*f,(rel.z-f*axis.z)/r);
    let d=jlength(local);if d<1.15{return false;}
    let n=unitJoint(local);
    var up=joint(0.0,1.0,0.0);if absf(n.y)>0.88{up=joint(1.0,0.0,0.0);}
    let u=unitJoint(jcross(n,up));let v=jcross(n,u);
    // Expand by a small guard in addition to the secant of fifteen degrees.
    let radius=1.0364*sqrt((d-1.0)/(d+1.0));
    var verticesCap:Joint[12];var i:i64=0;
    var x=radius;var y=0.0;
    while i<12{
        let p=plumeWorld(center,axis,r,offsetJoint(offsetJoint(n,u,x),v,y));
        if jdot(vectorTo(eye,p),viewAxes[..][3])<volumeNear+0.001{return false;}
        verticesCap[i]=p;
        let next=0.8660254037844386*x-0.5*y;
        y=0.5*x+0.8660254037844386*y;x=next;i+=1;
    }
    volumeFan(verticesCap[..],12,r,axis.y);plumeCaps+=1;return true;
}
fn volumeVertex(x:f64,y:f64,z:f64,r:f64,h:f64){
    point(x,y,z,r,h,1.0);
    data[(buffered-1)*12+7]=plumeZ as f32;
}
fn volumeQuad(x:f64,y:f64,z:f64,dx:f64,dy:f64,dz:f64,a:f64,b:f64,c:f64,r:f64,h:f64){
    volumeVertex(x,y,z,r,h);volumeVertex(x+dx,y+dy,z+dz,r,h);volumeVertex(x+a,y+b,z+c,r,h);
    volumeVertex(x+a,y+b,z+c,r,h);volumeVertex(x+dx,y+dy,z+dz,r,h);volumeVertex(x+dx+a,y+dy+b,z+dz+c,r,h);
}
fn emitFlame(x:f64,y:f64,z:f64,r:f64,h:f64,bend:f64,smoke:bool){
    emitPlume(x,y,z,r,h,bend,0.0,smoke,4.7*x+2.35*z);
}
fn emitPlume(x:f64,y:f64,z:f64,r:f64,h:f64,bend:f64,drift:f64,smoke:bool,seed:f64){
    // Pack a bounded phase below the smoke and spotlight tag thresholds.
    let turns=seed/6.283185307;
    surfaceMode=3.0+0.2*(turns-floor(turns));if smoke{surfaceMode+=0.5;}density=1.0;
    let mid=x+bend*0.5;let w=r+absf(bend)*0.5;
    let centerZ=z+0.5*drift;let extentZ=r+0.5*absf(drift);
    material(mid,y+0.5*h,centerZ,bend);plumeZ=drift;
    let lo=joint(mid-w,y,centerZ-extentZ);let hi=joint(mid+w,y+h,centerZ+extentZ);
    let outside=h>0.0 && r>0.0 && !nearHull(lo,hi);
    let capped=tightPlumes && outside && plumeCap(joint(mid,y+0.5*h,centerZ),joint(bend,h,drift),r);
    if !capped && outside && absf(bend)+absf(drift)>0.25*r{
        shearedHull(joint(x,y,z),joint(bend,h,drift),r);
    }else if !capped{volumeBox(lo,hi,r,h);}
    plumeZ=0.0;
    density=18.0;surfaceMode=0.0;
}
fn flameSpace(p:Ray,r:i64,h:i64,tilt:i64)->Ray{
    let y=divf(p.y,h);
    return Ray{x:divf(subf(p.x,mulf(tilt,y)),r),y:scale(y,2.0),z:divf(subf(p.z,mulf(component(21,3),y)),r)};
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
    op(4,61);word(3186);word(3190);word(3188);
    let param=pushRow(4);let time=component(param,3);
    let center=unpackRay(21);let radius=component(22,0);let heightF=component(22,1);let tilt=component(22,2);
    let smoke=above(component(22,3),3.25);
    let origin=unpackRay(param);let entry=unpackRay(23);
    let p=flameSpace(diff3(entry,center),radius,heightF,tilt);
    let offset=flameSpace(diff3(entry,origin),radius,heightF,tilt);
    let d=norm(offset);
    let closest=diff3(p,times3(d,dp(p,d)));
    let chord=inv(dp(closest,closest));
    let length=ext(31,sat(chord));
    let start=ext2(40,scale(length,-1.0),dp(p,d));
    let limit=plus(dp(p,d),mulf(subf(volumeRatio,lit(1.0)),ext(31,dp(offset,offset))));
    let span=ext2(40,lit(0.0),subf(ext2(37,length,limit),start));
    let alive=above(span,0.0);
    let end=fresh();let kill=fresh();op(3,247);word(end);word(0);op(4,250);word(alive);word(end);word(kill);
    op(2,248);word(kill);op(1,252);op(2,248);word(end);
    let phase=scale(subf(component(22,3),branchValue(lit(3.5),lit(3.0),smoke)),31.41592654);
    let metric=ext(31,divf(dp(diff3(entry,origin),diff3(entry,origin)),ext2(40,lit(0.000001),dp(offset,offset))));
    return marchGas(closest,d,start,span,phase,smoke,time,metric);
}
fn marchGas(closest:Ray,d:Ray,start:i64,span:i64,phase:i64,smoke:i64,time:i64,metric:i64)->i64{
    let count=3+settings[6]*2;
    let step=scale(span,1.0/(count as f64));
    let flow=mulf(time,branchValue(lit(2.48),lit(6.1),smoke));
    let flutter=scale(ext(13,plus(scale(time,11.8),scale(phase,0.32))),0.43);
    var trans=lit(1.0);var total=lit(0.0);var redLight=lit(0.0);var greenLight=lit(0.0);var blueLight=lit(0.0);
    var hotColumn=lit(0.0);
    var i:i64=0;
    while i<count{
        let position=plus(start,scale(step,(i as f64)+0.5));
        let q=sum3(closest,times3(d,position));
        let v=plus(scale(q.y,0.5),lit(0.5));
        // Warp a rising sheet with intersecting vortices in local flame space.
        let wave=subf(plus(phase,scale(q.y,4.7)),plus(flow,flutter));
        let roll=ext(13,plus(wave,plus(scale(q.z,3.8),scale(q.x,2.1))));
        let swirl=ext(14,plus(scale(wave,1.37),subf(scale(q.x,5.1),scale(q.z,2.9))));
        let x=plus(q.x,mulf(scale(v,0.42),roll));
        let z=plus(q.z,mulf(scale(v,0.35),swirl));
        let radial=plus(sq(x),sq(z));
        let rise=subf(scale(q.y,2.93),scale(flow,0.63));
        let coarse=vaporField(plus(scale(x,3.86),phase),plus(rise,scale(swirl,0.42)),scale(z,3.65));
        // Independent coordinates allow both filtered reads to overlap.
        let fine=vaporField(plus(scale(subf(x,z),5.86),scale(swirl,0.67)),plus(scale(rise,2.13),scale(roll,0.65)),plus(scale(plus(x,z),6.37),phase));
        let turbulence=plus(scale(coarse,0.91),plus(scale(fine,0.46),scale(roll,0.072)));
        let core=scale(sq(inv(v)),0.85);
        let fuel=sat(subf(plus(core,turbulence),radial));
        let rim=ease(sat(scale(inv(dp(q,q)),2.65)));
        let temperature=sat(plus(scale(fuel,1.42),scale(inv(v),0.14)));
        let ash=mulf(sq(v),sat(plus(subf(lit(0.39),radial),turbulence)));
        let cloud=sat(plus(subf(plus(lit(0.31),scale(v,0.61)),radial),scale(turbulence,1.14)));
        let envelope=mulf(rim,cloud);
        let sootDensity=scale(mulf(envelope,inv(v)),1.52);
        if heatOptics && firePass{
            // Transparent gas persists above the luminous core. The soot
            // envelope carries the cooling plume into the upper volume.
            let gas=mulf(envelope,plus(lit(0.32),scale(temperature,0.68)));
            hotColumn=plus(hotColumn,gas);
        }
        let density=branchValue(sootDensity,mulf(rim,plus(scale(fuel,5.7),scale(ash,2.3))),smoke);
        total=plus(total,density);
        let next=ext(27,scale(mulf(step,total),-1.0));
        let weight=subf(trans,next);
        // Scattering from below decays as the rising smoke cools.
        let energy=mulf(weight,branchValue(scale(sq(inv(v)),0.062),temperature,smoke));
        redLight=plus(redLight,energy);
        let green=mulf(energy,sq(temperature));
        greenLight=plus(greenLight,green);
        blueLight=plus(blueLight,mulf(green,sq(temperature)));
        trans=next;i+=1;
    }
    // Sum(T[i]-T[i+1]) equals the final opacity for the constant tint.
    let alpha=inv(trans);
    if heatOptics && firePass{
        // Convert the normalized integration step to world distance.
        let column=mulf(mulf(hotColumn,step),mulf(metric,branchValue(lit(0.53),lit(1.0),smoke)));
        save4(3191,vector(mulf(column,trans),lit(0.0),lit(0.0),alpha));
    }
    let rgb=Ray{x:plus(scale(alpha,0.034),scale(redLight,5.65)),y:plus(scale(alpha,0.028),scale(greenLight,1.73)),z:plus(scale(alpha,0.052),scale(blueLight,0.28))};
    if firePass{return vector(rgb.x,rgb.y,rgb.z,alpha);}
    let tau=mulf(step,total);
    let weighted=times3(rgb,divf(tau,ext2(40,alpha,lit(0.0000001))));
    return vector(weighted.x,weighted.y,weighted.z,tau);
}
// A convex proxy needs only the entry faces. When its interior crosses the
// camera clip plane, close the clipped hull with a single convex section.
const volumeNear:f64=0.0465;
fn volumeFan(poly:const Joint[:],count:i64,r:f64,h:f64){
    var i:i64=2;while i<count{
        let a=poly[0];let b=poly[i-1];let c=poly[i];
        volumeVertex(a.x,a.y,a.z,r,h);volumeVertex(b.x,b.y,b.z,r,h);volumeVertex(c.x,c.y,c.z,r,h);i+=1;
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
fn nearHull(lo:Joint,hi:Joint)->bool{
    let aspect=(width as f64)/maxf(1.0,height as f64);
    let margin=volumeNear*sqrt(1.0+(aspect*aspect+1.0)/(1.48*1.48))+0.001;
    return eyeX>=lo.x-margin && eyeX<=hi.x+margin && eyeY>=lo.y-margin && eyeY<=hi.y+margin && eyeZ>=lo.z-margin && eyeZ<=hi.z+margin;
}
// Inverse-shear the eye for the face tests, then emit the entry faces
// in world space. The end squares have identical radius at both heights.
fn shearedHull(root:Joint,axis:Joint,r:f64){
    let t=(eyeY-root.y)/axis.y;
    let x=eyeX-root.x-axis.x*t;let z=eyeZ-root.z-axis.z*t;
    if absf(x)>r{
        var side=r;if x<0.0{side= -r;}
        volumeQuad(root.x+side,root.y,root.z-r,axis.x,axis.y,axis.z,0.0,0.0,2.0*r,r,axis.y);
    }
    if t<0.0 || t>1.0{
        var p=root;if t>1.0{p=offsetJoint(root,axis,1.0);}
        volumeQuad(p.x-r,p.y,p.z-r,2.0*r,0.0,0.0,0.0,0.0,2.0*r,r,axis.y);
    }
    if absf(z)>r{
        var side=r;if z<0.0{side= -r;}
        volumeQuad(root.x-r,root.y,root.z+side,2.0*r,0.0,0.0,axis.x,axis.y,axis.z,r,axis.y);
    }
}
fn volumeBox(lo:Joint,hi:Joint,r:f64,h:f64){
    let dx=hi.x-lo.x;let dy=hi.y-lo.y;let dz=hi.z-lo.z;
    if dx<=0.0 || dy<=0.0 || dz<=0.0{return;}
    if nearHull(lo,hi){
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

// A periodic R8 scalar lattice. Only the seed field is resident, while
// temperature, deformation and optical depth are evaluated along each ray.
extern fn vkCmdCopyBufferToImage(cb:i64,src:i64,dst:i64,layout:i64,n:i64,regions:i64);
var vaporImage:i64=0;var vaporView:i64=0;var vaporSampler:i64=0;
var vaporUpload:i64=0;var vaporBarrier:i64=0;var vaporCopy:i64=0;var vaporDirty:bool=false;
fn prepareVapor(){
    let im=record(14);put(im+20,2);put(im+24,9);
    put(im+28,64);put(im+32,64);put(im+36,64);
    put(im+40,1);put(im+44,1);put(im+48,1);put(im+56,6);
    let out=record(0);check(vkCreateImage(device,addr(im),0,addr(out)));
    vaporImage=read64(out);bindResource(vaporImage,true);
    let vi=record(15);wide(vi+24,vaporImage);put(vi+32,2);put(vi+36,9);
    put(vi+56,1);put(vi+64,1);put(vi+72,1);
    check(vkCreateImageView(device,addr(vi),0,addr(out)));vaporView=read64(out);
    let s=record(31);put(s+20,1);put(s+24,1);
    check(vkCreateSampler(device,addr(s),0,addr(out)));vaporSampler=read64(out);
    vaporUpload=buffer(262144,1);
    let mapped=bindResource(read64(vaporUpload),false);
    var layer:u8[4096];var stateV:i64=134733;var k:i64=0;
    while k<64{
        var i:i64=0;while i<4096{
            stateV=(stateV*1664525+1013904223)&4294967295;
            layer[i]=(stateV>>24) as u8;i+=1;
        }
        memcpy(mapped+k*4096,unsafe_c_bits(unsafe_c_address<c_ptr<u8>>(layer[0])) as i64,4096);k+=1;
    }
    vaporBarrier=record(45);let b=vaporBarrier;
    put(b+32,4294967295);put(b+36,4294967295);wide(b+40,vaporImage);
    put(b+48,1);put(b+56,1);put(b+64,1);
    vaporCopy=record(0);put(vaporCopy+16,1);put(vaporCopy+28,1);
    put(vaporCopy+44,64);put(vaporCopy+48,64);put(vaporCopy+52,64);vaporDirty=true;
}
fn uploadVapor(){
    if !vaporDirty{return;}
    let b=vaporBarrier;put(b+20,4096);put(b+28,7);
    vkCmdPipelineBarrier(commands,1,4096,0,0,0,0,0,1,addr(b));
    vkCmdCopyBufferToImage(commands,read64(vaporUpload),vaporImage,7,1,addr(vaporCopy));
    put(b+16,4096);put(b+20,32);put(b+24,7);put(b+28,5);
    vkCmdPipelineBarrier(commands,4096,128,0,0,0,0,0,1,addr(b));
    vaporDirty=false;
}
fn vaporCoordinate(p:i64)->i64{
    return scale(plus(plus(ext(8,p),ease(ext(10,p))),lit(0.5)),1.0/64.0);
}
fn vaporField(x:i64,y:i64,z:i64)->i64{
    let u=vaporCoordinate(x);let v=vaporCoordinate(y);let w=vaporCoordinate(z);
    let p=fresh();op(6,80);if firePass{word(3189);}else{word(57);}word(p);word(u);word(v);word(w);
    let id=fresh();op(7,88);word(4);word(id);word(3190);word(p);word(2);word(lit(0.0));
    return subf(component(id,0),lit(0.5));
}

// First 24 bytes are VkAabbPositionsKHR. Two float4s after the padded
// bounds describe the exact sheared ellipsoid used in the camera pass.
var gasRecords:f32[4096];var reflectionLimit:i64=0;
fn packPlume(i:i64,p:Plume){
    let k=i*16;
    // Support of a sheared unit sphere along each axis is the norm
    // of the corresponding transform row, plus a float rounding margin.
    let w=sqrt(p.r*p.r+0.25*p.b*p.b)+0.0002;
    let depth=sqrt(p.r*p.r+0.25*p.drift*p.drift)+0.0002;
    gasRecords[k]=(p.x+0.5*p.b-w) as f32;
    gasRecords[k+1]=(p.y-0.0002) as f32;gasRecords[k+2]=(p.z+0.5*p.drift-depth) as f32;
    gasRecords[k+3]=(p.x+0.5*p.b+w) as f32;
    gasRecords[k+4]=(p.y+p.h+0.0002) as f32;gasRecords[k+5]=(p.z+0.5*p.drift+depth) as f32;
    gasRecords[k+8]=(p.x+0.5*p.b) as f32;gasRecords[k+9]=(p.y+0.5*p.h) as f32;
    gasRecords[k+10]=(p.z+0.5*p.drift) as f32;gasRecords[k+11]=p.r as f32;
    gasRecords[k+12]=p.h as f32;gasRecords[k+13]=p.b as f32;gasRecords[k+14]=p.drift as f32;
    let turns=p.seed/6.283185307;
    gasRecords[k+15]=(3.0+0.2*(turns-floor(turns))) as f32;
}
fn uploadPlumes(){
    let dest=read64(plumeBuffer+16);
    uploadVertices(dest,gasRecords[..reflectedCount*16]);
}
fn gasRow(index:i64)->i64{
    let p=fresh();op(6,65);word(3004);word(p);word(3194);word(43);word(index);
    let id=fresh();load4(id,p);return id;
}
fn toGas(v:Ray,r:i64,params:i64)->Ray{
    let y=divf(v.y,component(params,0));
    return Ray{x:divf(subf(v.x,mulf(component(params,1),y)),r),y:scale(y,2.0),z:divf(subf(v.z,mulf(component(params,2),y)),r)};
}
fn reflectedChord(origin:Ray,dir:Ray,limit:i64)->i64{
    let id=fresh();op(5,6023);word(42);word(id);word(63);word(43);
    let k=integerOp(132,id,47);
    let center=gasRow(integerOp(128,k,45));let params=gasRow(integerOp(128,k,46));
    let r=component(center,3);
    let p=toGas(diff3(origin,unpackRay(center)),r,params);
    let velocity=toGas(dir,r,params);let d=norm(velocity);
    let projection=dp(p,d);let closest=diff3(p,times3(d,projection));
    let half=ext(31,sat(inv(dp(closest,closest))));
    let start=ext2(40,scale(half,-1.0),projection);
    let stop=ext2(37,half,plus(projection,mulf(limit,ext(31,dp(velocity,velocity)))));
    let span=subf(stop,start);let end=fresh();let miss=fresh();
    pathBranch(above(span,0.0),end,miss);
    // The reflection stream contains flames only. Specialize the shared
    // integrator without changing the camera's smoke response.
    let smoke=above(lit(0.0),0.5);
    let phase=scale(subf(component(params,3),lit(3.0)),31.41592654);
    let value=marchGas(closest,d,start,span,phase,smoke,component(pushRow(4),3),0);
    let hit=fresh();op(2,249);word(hit);op(2,248);word(hit);op(2,249);word(end);
    op(2,248);word(miss);let zero=vector(lit(0.0),lit(0.0),lit(0.0),lit(0.0));
    op(2,249);word(end);op(2,248);word(end);
    return mergeRGB(value,zero,hit,miss);
}
// Mask 2 sees only procedural bounds. No candidate is committed, so every
// intersected plume contributes up to the nearest solid hit on mask 1.
fn reflectPlumes(origin:Ray,dir:Ray,background:Ray,eligible:i64)->Ray{
    let count=component(pushRow(7),2);
    let end=fresh();let skip=fresh();pathBranch(above(branchValue(count,lit(0.0),eligible),0.0),end,skip);
    op(4,61);word(3186);word(3190);word(3188);
    let o=rayVector(origin);let d=rayVector(dir);
    op(9,4473);word(63);word(3010);word(43);word(45);word(o);word(lit(0.0));word(d);word(reflectionLimit);
    let zero=vector(lit(0.0),lit(0.0),lit(0.0),lit(0.0));
    let init=fresh();let head=fresh();let body=fresh();let tail=fresh();let done=fresh();
    let sum=fresh();let next=fresh();let more=fresh();
    op(2,249);word(init);op(2,248);word(init);op(2,249);word(head);op(2,248);word(head);
    op(7,245);word(4);word(sum);word(zero);word(init);word(next);word(tail);
    op(4,4477);word(17);word(more);word(63);
    op(4,246);word(done);word(tail);word(2);op(4,250);word(more);word(body);word(done);
    op(2,248);word(body);let chord=reflectedChord(origin,dir,reflectionLimit);
    op(2,249);word(tail);op(2,248);word(tail);
    op(5,129);word(4);word(next);word(sum);word(chord);op(2,249);word(head);
    op(2,248);word(done);
    // Optical-depth weighted mixture avoids dependence on BVH visit order.
    let tau=component(sum,3);let trans=ext(27,scale(tau,-1.0));
    let gas=times3(unpackRay(sum),divf(inv(trans),ext2(40,tau,lit(0.0000001))));
    let rgb=sum3(gas,times3(background,trans));
    let value=vector(rgb.x,rgb.y,rgb.z,trans);let active=fresh();
    op(2,249);word(active);op(2,248);word(active);op(2,249);word(end);
    op(2,248);word(skip);let clear=packRay(background);op(2,249);word(end);op(2,248);word(end);
    let result=mergeRGB(value,clear,active,skip);
    if liquidPass{indirectWater=times3(indirectWater,component(result,3));}
    return unpackRay(result);
}
