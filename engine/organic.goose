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
