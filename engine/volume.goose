// The three facing facets bound the ray interval of a tilted ellipsoid.
// Each proxy carries its center and dimensions, independent of arena assets.
fn volumeQuad(x:f64,y:f64,z:f64,dx:f64,dy:f64,dz:f64,a:f64,b:f64,c:f64,r:f64,h:f64){
    point(x,y,z,r,h,1.0);point(x+dx,y+dy,z+dz,r,h,1.0);point(x+a,y+b,z+c,r,h,1.0);
    point(x+a,y+b,z+c,r,h,1.0);point(x+dx,y+dy,z+dz,r,h,1.0);point(x+dx+a,y+dy+b,z+dz+c,r,h,1.0);
}
fn emitFlame(x:f64,y:f64,z:f64,r:f64,h:f64,bend:f64,smoke:bool){
    surfaceMode=3.0;if smoke{surfaceMode=3.5;}density=1.0;
    let mid=x+bend*0.5;let w=r+absf(bend)*0.5;
    material(mid,y+0.5*h,z,bend);
    var a=mid-w;if eyeX>mid{a=mid+w;}
    var b=y;if eyeY>y+0.5*h{b=y+h;}
    var c=z-r;if eyeZ>z{c=z+r;}
    volumeQuad(a,y,z-r,0.0,h,0.0,0.0,0.0,2.0*r,r,h);
    volumeQuad(mid-w,b,z-r,2.0*w,0.0,0.0,0.0,0.0,2.0*r,r,h);
    volumeQuad(mid-w,y,c,2.0*w,0.0,0.0,0.0,h,0.0,r,h);
    density=18.0;surfaceMode=0.0;
}
fn flameSpace(p:Ray,r:i64,h:i64,tilt:i64)->Ray{
    let y=divf(p.y,h);
    return Ray{x:divf(subf(p.x,mulf(tilt,y)),r),y:scale(y,2.0),z:divf(p.z,r)};
}
fn fireColor()->i64{
    let param=pushRow(4);let time=component(param,3);
    let center=unpackRay(21);let radius=component(22,0);let heightF=component(22,1);let tilt=component(22,2);
    let smoke=above(component(22,3),3.25);
    let origin=unpackRay(param);let entry=unpackRay(23);
    let p=flameSpace(diff3(entry,center),radius,heightF,tilt);
    let d=norm(flameSpace(diff3(entry,origin),radius,heightF,tilt));
    let closest=diff3(p,times3(d,dp(p,d)));
    let chord=inv(dp(closest,closest));let alive=above(chord,0.0);
    let end=fresh();let kill=fresh();op(3,247);word(end);word(0);op(4,250);word(alive);word(end);word(kill);
    op(2,248);word(kill);op(1,252);op(2,248);word(end);
    let length=ext(31,chord);
    let count=3+settings[6]*2;
    let step=scale(length,2.0/(count as f64));
    let phase=plus(scale(center.x,4.7),scale(center.z,2.35));
    let flow=mulf(time,branchValue(lit(2.48),lit(6.1),smoke));
    let flutter=scale(ext(13,plus(scale(time,11.8),scale(phase,0.32))),0.43);
    var trans=lit(1.0);var redLight=lit(0.0);var greenLight=lit(0.0);var blueLight=lit(0.0);
    var i:i64=0;
    while i<count{
        let q=sum3(closest,times3(d,scale(length,((2*i+1) as f64)/(count as f64)-1.0)));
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
