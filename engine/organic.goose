// A staggered field of rounded, overlapping plates in the rest pose.
// The footprint attenuates only detail above the local pixel bandwidth.
fn plates(u:i64,v:i64,noise:i64)->i64{
    let size=plus(lit(1.0),scale(sat(scale(subf(v,lit(1.67)),4.9)),0.33));
    let y=plus(plus(scale(v,48.0),scale(noise,2.64)),scale(sat(scale(subf(v,lit(1.67)),4.9)),4.5));
    let x=plus(plus(scale(u,35.0),scale(noise,3.71)),scale(ext(8,y),0.5));
    let variation=hash2(ext(8,x),ext(8,y));
    let s=subf(ext(10,x),plus(lit(0.445),scale(variation,0.11)));let t=subf(ext(10,y),lit(0.5));
    let radius=plus(lit(3.21),scale(variation,0.96));
    let d=plus(mulf(sq(s),radius),mulf(scale(sq(plus(t,scale(sq(s),0.62))),3.9),size));
    let shape=mulf(sat(scale(subf(lit(1.03),d),3.65)),plus(lit(0.83),scale(variation,0.29)));
    let freq=plus(ext(4,deriv(x,207)),ext(4,deriv(y,208)));
    return blend(mulf(shape,plus(lit(0.79),scale(t,0.41))),lit(0.57),sat(scale(subf(freq,lit(0.42)),2.0)));
}
fn leafTissue(u:i64,v:i64)->i64{
    let phase=plus(scale(v,161.0),plus(scale(ext(4,u),10.7),scale(sq(u),2.71)));
    let band=plus(ext(4,deriv(phase,207)),ext(4,deriv(phase,208)));
    let attenuation=inv(sat(scale(band,0.26)));
    let vein=mulf(attenuation,falloff(scale(sq(ext(13,phase)),27.0)));
    let spine=falloff(scale(sq(u),245.0));
    return sat(plus(plus(scale(spine,0.79),scale(vein,0.42)),scale(sq(u),0.12)));
}
// Approximate a backlit leaf as an absorbing slab with a thicker midrib.
fn leafLight(base:i64,n:Ray,sun:Ray,view:Ray,veins:i64,visibility:i64,absorb:f64)->i64{
    let side=dp(n,sun);let back=sat(scale(side,-1.0));
    let thickness=plus(lit(0.39),scale(veins,1.26));
    let optical=divf(thickness,plus(lit(0.32),scale(back,0.68)));
    let transmit=ext(27,scale(optical,-absorb));
    let forward=plus(lit(1.0),scale(sq(sat(scale(dp(view,sun),-1.0))),1.74));
    let backlit=mulf(mulf(back,transmit),forward);
    let response=plus(scale(sat(side),1.18),scale(backlit,2.52));
    let irradiance=plus(lit(0.22),mulf(response,plus(lit(0.12),scale(visibility,0.88))));
    return mulf(mulf(base,irradiance),plus(lit(0.76),scale(veins,0.58)));
}
// Fold and rotate surface UVs at successive scales to form an animated inlay.
fn prismInlay(a:i64,b:i64,t:i64)->i64{
    var x=subf(a,lit(1.45));var y=scale(subf(b,lit(2.96)),0.54);
    let angle=plus(lit(0.64),scale(ext(13,scale(t,0.69)),0.34));
    let c=ext(14,angle);let s=ext(13,angle);var glow=lit(0.0);
    var j:i64=0;while j<4{
        let u=subf(mulf(x,c),mulf(y,s));let v=plus(mulf(x,s),mulf(y,c));
        x=subf(scale(ext(4,u),1.69),lit(0.89));y=subf(scale(ext(4,v),1.69),lit(0.87));
        let r=subf(plus(sq(x),sq(y)),lit(0.38));
        glow=plus(glow,scale(falloff(scale(sq(r),860.0)),1.0/(1.0+(j as f64)*0.43)));j+=1;
    }
    return glow;
}

// Cylindrical pattern coordinates in two reserved smooth bark lanes.
// Both endpoints of the angular seam are represented exactly in float32.
var barkCoordinates:bool=true;
const barkTagMin:f64= -1.25;
const barkTagMax:f64= -1.0625;
const barkHeightBase:f64= -0.296875;
fn cylindricalTag(tag:f64)->bool{return tag>=barkTagMin && tag<=barkTagMax;}
fn barkVertex(p:Joint,n:Joint,turn:f64,h:f64){
    curved(p.x,p.y,p.z,n.x,n.y,n.z);
    if !barkCoordinates{return;}
    let k=(buffered-1)*12;
    data[k+10]=(barkHeightBase+h/384.0) as f32;
    data[k+11]=(barkTagMin+turn*(barkTagMax-barkTagMin)) as f32;
}
// Periodic across the circumference, continuous along the growth axis.
// Wrap lattice indices before hashing, including the cell across the seam.
fn ringField(turn:i64,h:i64,cells:f64)->i64{
    let x=scale(ext(10,turn),cells);
    let i=ext(8,x);let j=ext(8,h);let u=ease(ext(10,x));let v=ease(ext(10,h));
    let right=scale(ext(10,scale(plus(i,lit(1.0)),1.0/cells)),cells);
    let top=plus(j,lit(1.0));
    return blend(blend(hash2(i,j),hash2(right,j),u),blend(hash2(i,top),hash2(right,top),u),v);
}
fn barkLayers(turn:i64,h:i64,span:i64)->Ray{
    let drift=ringField(turn,scale(h,0.87),8.0);
    let fluting=ringField(turn,scale(h,3.8),32.0);
    let path=plus(turn,plus(scale(drift,0.041),scale(fluting,0.009)));
    let shelves=ringField(path,scale(h,3.8),64.0);
    let strips=ringField(plus(path,scale(shelves,0.006)),scale(h,11.3),256.0);
    let grain=ringField(path,scale(h,84.0),1024.0);
    let fine=falloff(sq(scale(span,167.0)));
    let mid=falloff(sq(scale(span,45.0)));
    let micro=mulf(fine,subf(grain,lit(0.5)));
    let fibers=mulf(mid,subf(strips,lit(0.5)));
    // Fractures follow irregular plate boundaries. Their surface slopes
    // and albedo share the same coordinates throughout skeletal motion.
    let crack=subf(plus(shelves,scale(fibers,0.31)),lit(0.49));
    let groove=falloff(scale(sq(crack),233.0));
    let split=mulf(mid,falloff(scale(sq(subf(strips,lit(0.32))),693.0)));
    let relief=plus(scale(shelves,0.009),plus(scale(fibers,0.0045),scale(micro,0.00042)));
    let height=subf(relief,plus(scale(groove,0.009),scale(split,0.003)));
    let tint=plus(lit(0.93),plus(scale(fibers,0.72),plus(scale(micro,0.73),scale(drift,0.47))));
    let colony=ringField(plus(turn,scale(fluting,0.021)),scale(h,5.3),16.0);
    let islands=plus(colony,plus(scale(fibers,0.19),scale(micro,0.34)));
    let threshold=plus(lit(0.64),scale(sat(scale(h,0.49)),0.14));
    let lichen=mulf(mid,ease(sat(scale(subf(islands,threshold),8.0))));
    let flake=plus(scale(micro,0.00042),scale(lichen,0.0013));
    return Ray{x:plus(height,flake),y:subf(tint,plus(scale(groove,0.54),scale(split,0.21))),z:lichen};
}

// Resolve the iris and pupil in continuous eye coordinates. Fade fine
// radial fibers when a fragment covers a substantial fraction of the iris.
fn irisPigment(tag:i64,grain:i64,active:i64)->Ray{
    let x=scale(plus(tag,lit(1.32)),1.0/(0.044*0.43));
    let y=scale(plus(grain,lit(0.431)),1.0/(0.009*0.63));
    let span=plus(plus(ext(4,deriv(x,207)),ext(4,deriv(x,208))),plus(ext(4,deriv(y,207)),ext(4,deriv(y,208))));
    let end=fresh();let other=fresh();pathBranch(active,end,other);
    let r=ext(31,plus(sq(x),sq(y)));
    let angle=ext2(25,y,plus(x,lit(0.00001)));
    let turn=scale(angle,1.0/6.28318530718);
    let bundles=ringField(turn,scale(r,4.7),32.0);
    let drift=plus(turn,scale(mulf(bundles,r),0.017));
    let fibers=ringField(drift,scale(r,8.5),128.0);
    let fine=mulf(inv(sat(scale(span,14.0))),subf(fibers,lit(0.5)));
    let wideBand=mulf(inv(sat(scale(span,4.0))),subf(bundles,lit(0.5)));
    let ring=plus(lit(0.79),plus(scale(fine,0.65),scale(wideBand,0.48)));
    let outer=ease(sat(scale(subf(plus(lit(0.99),scale(wideBand,0.09)),r),5.2)));
    let inner=ease(sat(scale(subf(r,plus(lit(0.44),scale(fine,0.032))),14.0)));
    let pigment=mulf(mulf(outer,inner),ring);
    let dark=plus(lit(0.018),scale(ease(sat(scale(subf(r,lit(0.98)),5.0))),0.073));
    let iris=Ray{x:plus(dark,scale(pigment,0.153)),y:plus(dark,scale(pigment,0.361)),z:plus(scale(dark,1.4),scale(pigment,0.416))};
    return pathMerge(iris,unpackRay(21),end,other);
}
