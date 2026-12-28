// Use the same latitude bands and diagonal as rigOval. Project the bind
// position onto its triangle so the ribbon root cannot hover over a chord.
fn coatAnchor(a:f64,v:f64,u:f64,n:i64,taper:f64)->Joint{
    let bands=ovalBands(n) as f64;
    let col=a*(n as f64)/6.283185307;
    let row=(atan2(v,u)+1.570796327)*bands/3.141592654;
    let i=floor(col);let j=floor(row);
    let s=col-i;let t=row-j;
    let low=3.141592654*j/bands-1.570796327;
    let high=3.141592654*(j+1.0)/bands-1.570796327;
    let left=6.283185307*i/(n as f64);let right=6.283185307*(i+1.0)/(n as f64);
    let y0=sin(low);let y1=sin(high);
    let r0=cos(low)*(1.0-y0*taper);let r1=cos(high)*(1.0-y1*taper);
    let leftRadius=r0*maxf(0.0,1.0-s-t)+r1*minf(t,1.0-s);
    let rightRadius=r1*maxf(0.0,s+t-1.0)+r0*minf(s,1.0-t);
    return joint(cos(left)*leftRadius+cos(right)*rightRadius,y0+(y1-y0)*t,sin(left)*leftRadius+sin(right)*rightRadius);
}
fn coat(x:f64,y:f64,z:f64,w:f64,h:f64,d:f64,lean:f64,taper:f64,n:i64,clumps:i64,len:f64){
    material(0.483,0.374,0.306,-0.746);
    oval(x,y,z,w,h,d,lean,taper,n);
    var i:i64=0;while i<clumps{
        let f=((i as f64)+0.5)/(clumps as f64);let v=2.0*f-1.0;
        let a=(i as f64)*2.399963+(noise(v,3.8)-0.5)*0.041;
        let c=cos(a);let s=sin(a);let u=sqrt(1.0-v*v);
        let anchor=coatAnchor(a,v,u,n,taper);
        let p=joint(x+lean*anchor.y+w*anchor.x,y+h*anchor.y,z+d*anchor.z);
        let normal=unitJoint(joint(c*u/w,(v*(1.0-v*taper)+taper*u*u-lean*c*u/w)/h,s*u/d));
        let jitter=noise(v,a);
        let drift=0.28*sin(7.0*p.x+4.0*p.z)+0.36*(jitter-0.5);
        let tangent=bendPlane(normal,joint(drift,-0.98,0.71+0.22*sin(p.x*11.0)));
        let axis=unitJoint(offsetJoint(tangent,normal,0.34+0.39*jitter));
        let tuft=offsetJoint(p,axis,len*(0.47+noise(a,v)*0.49));
        let strand=(0.010+0.009*jitter)*sqrt(w*d);
        let side=jcross(normal,tangent);
        let l=0.414+0.142*jitter+0.058*v;
        let mid=offsetJoint(offsetJoint(p,vectorTo(p,tuft),0.53),normal,0.076*len);
        fiberPoint(p,side,strand,normal,l,0.0);fiberPoint(p,side,-strand,normal,l,0.0);
        if i%4==0{
            fiberPoint(mid,side,strand*0.57,normal,l,0.5);fiberPoint(mid,side,strand*0.57,normal,l,0.5);
            fiberPoint(p,side,-strand,normal,l,0.0);fiberPoint(mid,side,-strand*0.57,normal,l,0.5);
            fiberPoint(mid,side,strand*0.57,normal,l,0.5);fiberPoint(mid,side,-strand*0.57,normal,l,0.5);
        }
        fiberPoint(tuft,side,0.0,normal,l,1.0);i+=1;
    }
    standardSurface();
}
fn fiberPoint(p:Joint,side:Joint,width:f64,n:Joint,l:f64,f:f64){
    let shift=l*(0.91+0.21*f);
    material(shift,shift*0.791,shift*0.608,-0.774-f*0.042);
    let q=offsetJoint(p,side,width);
    let normal=offsetJoint(n,side,width*3.1);
    curved(q.x,q.y,q.z,normal.x,normal.y-0.061*f,normal.z+0.094*f);
}

// Two decorrelated scales follow the rest-space flow. Fade each octave
// before its frequency exceeds the fragment footprint.
fn coatGrain(u:i64,v:i64,base:i64,enabled:i64)->i64{
    if plainMaterials{return lit(0.0);}
    let flow=plus(u,plus(scale(base,0.043),scale(ext(13,plus(scale(v,4.7),scale(u,6.1))),0.064)));
    let footprint=plus(ext(4,deriv(flow,207)),ext(4,deriv(flow,208)));
    let end=fresh();let skip=fresh();pathBranch(enabled,end,skip);
    let coarse=field(scale(flow,64.0),scale(v,9.3));
    let fine=field(plus(scale(flow,193.0),scale(coarse,1.6)),scale(v,24.7));
    let a=mulf(subf(coarse,lit(0.5)),inv(sat(scale(footprint,67.0))));
    let b=mulf(subf(fine,lit(0.5)),inv(sat(scale(footprint,199.0))));
    return pathMerge(gray(plus(scale(a,1.27),scale(b,1.72))),gray(lit(0.0)),end,skip).x;
}
fn coatSheen(tangent:Ray,view:Ray,light:Ray,nv:i64)->i64{
    let half=sum3(view,light);
    let band=sat(inv(divf(sq(dp(tangent,half)),plus(lit(0.00000001),dp(half,half)))));
    let axial=sq(sq(sq(band)));
    return mulf(axial,plus(lit(0.026),scale(sq(inv(nv)),0.217)));
}

// A one-dimensional value field along the cross section of a fiber bundle.
// Hash integer cells only. Interpolated material attributes never enter the
// hash, so subpixel changes in a posed triangle cannot reseed its pattern.
var fiberBundles:bool=true;
var vaneRelief:bool=false;
struct VaneSample {response:Ray,dx:i64,dy:i64,slope:i64}
fn fiberNoise(q:i64)->i64{
    let cell=ext(8,q);let w=ease(ext(10,q));
    let a=hash2(cell,lit(0.713));let b=hash2(plus(cell,lit(1.0)),lit(0.713));
    return subf(scale(blend(a,b,w),2.0),lit(1.0));
}
fn resolvedFiber(coord:i64)->i64{
    let span=ext(31,plus(sq(deriv(coord,207)),sq(deriv(coord,208))));
    return inv(ease(sat(scale(subf(span,lit(0.24)),1.31578947))));
}
// The two sides of a shaft have independent spacing and curvature. The
// coordinate is tied to the undeformed vane, with no camera or time seed.
fn barbResponse(u:i64,v:i64,grainID:i64,shaft:i64,enabled:i64)->VaneSample{
    let side=ext(6,u);let r=ext(4,u);
    let seed=scale(grainID,713.43);
    let phase=plus(seed,scale(side,17.13));
    let tilt=plus(lit(0.043),scale(ext(13,phase),0.017));
    let bend=plus(mulf(r,tilt),scale(sq(r),0.014));
    let arc=subf(v,mulf(bend,subf(lit(1.19),scale(v,0.42))));
    let warp=scale(ext(13,plus(phase,plus(scale(arc,16.3),scale(u,1.84)))),0.004);
    var root=plus(arc,mulf(r,warp));
    if vaneRelief{
        let curl=ext(13,plus(scale(arc,47.0),plus(phase,scale(r,3.8))));
        root=plus(root,scale(mulf(sq(r),curl),0.0065));
    }
    let spacing=plus(lit(263.0),scale(ext(13,scale(phase,1.73)),51.0));
    let fine=plus(mulf(root,spacing),phase);
    let group=plus(scale(root,83.7),scale(phase,0.731));
    let coarse=plus(scale(root,19.4),scale(phase,0.247));
    // Evaluate screen derivatives before divergent control flow.
    let sx=deriv(fine,207);let sy=deriv(fine,208);
    let span=ext(31,plus(sq(sx),sq(sy)));
    let f=inv(ease(sat(scale(subf(span,lit(0.24)),1.31578947))));
    let g=resolvedFiber(group);let c=resolvedFiber(coarse);
    var resolved=lit(0.0);var angle=lit(0.0);var gradient=lit(0.0);
    if vaneRelief{
        // Fade the first harmonic before its projected period reaches two pixels.
        resolved=inv(ease(sat(scale(subf(span,lit(0.18)),3.125))));
        angle=scale(fine,6.283185307);
        gradient=scale(mulf(mulf(resolved,inv(shaft)),ext(13,angle)),-0.00085);
    }
    let end=fresh();let skip=fresh();pathBranch(enabled,end,skip);
    let strand=mulf(f,fiberNoise(fine));let tuft=mulf(g,fiberNoise(group));
    let drift=mulf(c,fiberNoise(coarse));
    var comb=plus(scale(strand,0.94),scale(tuft,0.39));
    if vaneRelief{
        let groove=mulf(resolved,ext(14,angle));
        comb=plus(scale(comb,0.79),scale(groove,0.39));
    }
    let edge=sq(sat(r));
    let split=mulf(edge,sat(scale(subf(tuft,lit(0.46)),2.0)));
    let contrast=subf(plus(scale(comb,0.242),scale(drift,0.064)),scale(split,0.39));
    let color=plus(plus(lit(0.956),scale(shaft,0.235)),mulf(contrast,inv(shaft)));
    let rough=subf(plus(lit(0.76),plus(scale(drift,0.043),scale(tuft,0.026))),scale(shaft,0.18));
    let response=pathMerge(Ray{x:comb,y:color,z:rough},gray(lit(0.0)),end,skip);
    return VaneSample{response:response,dx:sx,dy:sy,slope:gradient};
}
