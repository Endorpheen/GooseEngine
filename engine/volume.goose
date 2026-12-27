// The three facing facets bound the ray interval of a tilted ellipsoid.
// Each proxy carries its center and dimensions, independent of arena assets.
fn volumeQuad(x:f64,y:f64,z:f64,dx:f64,dy:f64,dz:f64,a:f64,b:f64,c:f64,r:f64,h:f64){
    point(x,y,z,r,h,1.0);point(x+dx,y+dy,z+dz,r,h,1.0);point(x+a,y+b,z+c,r,h,1.0);
    point(x+a,y+b,z+c,r,h,1.0);point(x+dx,y+dy,z+dz,r,h,1.0);point(x+dx+a,y+dy+b,z+dz+c,r,h,1.0);
}
fn emitFlame(x:f64,y:f64,z:f64,r:f64,h:f64,bend:f64){
    surfaceMode=3.0;density=1.0;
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
    let phase=plus(scale(center.x,13.7),scale(center.z,4.35));
    let flow=scale(time,6.1);
    var trans=lit(1.0);var redLight=lit(0.0);var greenLight=lit(0.0);var blueLight=lit(0.0);
    var i:i64=0;
    while i<count{
        let q=sum3(closest,times3(d,scale(length,((2*i+1) as f64)/(count as f64)-1.0)));
        let v=plus(scale(q.y,0.5),lit(0.5));
        let flicker=ext(13,plus(scale(time,11.8),scale(phase,0.32)));
        let wave=subf(plus(phase,scale(q.y,3.5)),plus(flow,scale(flicker,0.43)));
        let x=plus(q.x,mulf(scale(v,0.39),ext(13,plus(wave,scale(q.z,3.1)))));
        let z=plus(q.z,mulf(scale(v,0.25),ext(14,plus(wave,scale(q.x,3.8)))));
        let noise=ext(13,plus(scale(x,8.0),plus(scale(wave,1.3),scale(z,5.2))));
        let radial=plus(sq(x),sq(z));
        let eddy=ext(13,plus(scale(wave,2.4),plus(scale(x,14.6),scale(z,8.4))));
        let fuel=sat(subf(plus(inv(v),plus(scale(noise,0.168),scale(eddy,0.092))),radial));
        let density=mulf(fuel,inv(scale(v,0.6)));
        let absorption=inv(ext(27,scale(mulf(step,density),-4.9)));
        let weight=mulf(trans,absorption);
        let energy=mulf(weight,fuel);
        redLight=plus(redLight,scale(energy,6.1));
        greenLight=plus(greenLight,scale(mulf(energy,fuel),2.3));
        blueLight=plus(blueLight,scale(mulf(energy,sq(fuel)),0.34));
        trans=mulf(trans,inv(absorption));i+=1;
    }
    return vector(redLight,greenLight,blueLight,inv(trans));
}
