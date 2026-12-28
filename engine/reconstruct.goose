// Spatial reconstruction touches the secondary-radiance attachment only.
// No temporal history or resampling of the direct-light image.
var indirectImage:i64=0;
var receiverFilter:bool=true;var transportReceiver:i64=0;
fn indirectAt(u:i64,v:i64)->i64{
    let uv=fresh();op(5,80);word(51);word(uv);word(u);word(v);
    let id=fresh();op(7,88);word(4);word(id);word(3102);word(uv);word(2);word(lit(0.0));return id;
}
var guideFootprint:bool=true;var depthFootprint:bool=true;var reuseDepthQuad:bool=true;
// A bilinear depth can describe a fictitious surface between two layers.
// Check all four contributing depths before accepting filtered radiance.
fn depthQuad(x:i64,y:i64)->i64{return alphaQuad(56,x,y);}
fn alphaQuad(source:i64,x:i64,y:i64)->i64{
    let uv=fresh();op(5,80);word(51);word(uv);word(x);word(y);
    let quad=fresh();op(6,96);word(4);word(quad);word(source);word(uv);word(46);
    return quad;
}
fn depthSpread(quad:i64,depth:i64)->i64{
    var worst=lit(0.0);var j:i64=0;while j<4{
        let z=ext(4,component(quad,j));
        worst=ext2(40,worst,ext(4,subf(depth,z)));j+=1;
    }
    return worst;
}
fn quadDepth(quad:i64,x:i64,y:i64)->i64{
    let a=ext(10,subf(scale(x,width as f64),lit(0.5)));
    let b=ext(10,subf(scale(y,height as f64),lit(0.5)));
    let upper=blend(component(quad,3),component(quad,2),a);
    let lower=blend(component(quad,0),component(quad,1),a);
    return blend(upper,lower,b);
}
fn filterTransport(u:i64,v:i64,depth:i64,dx:i64,dy:i64)->Ray{
    op(4,61);word(53);word(3102);word(3101);
    let guide=indirectAt(u,v);let n=component(guide,3);
    // The projected unit normal is bounded below by -sqrt(1+.44²+.19²).
    // Liquid guides can also be positive coverage or the pool tag 3.
    let end=fresh();let skip=fresh();
    if receiverFilter{pathBranch(above(n,-1.25),end,skip);}
    var result=unpackRay(guide);var weight=lit(1.0);
    let tolerance=plus(lit(0.026),scale(depth,0.013));
    var i:i64=0;var taps:i64=8;
    if rayMode==3{taps=20;}
    while i<taps{
        let r=0.46+sqrt(((i as f64)+0.4)/(taps as f64))*4.1;
        let phi=(i as f64)*2.399963;
        let x=plus(u,scale(dx,r*cos(phi)));let y=plus(v,scale(dy,r*sin(phi)));
        let sample=indirectAt(x,y);
        var quad:i64=0;if depthFootprint{quad=depthQuad(x,y);}
        var z:i64=0;
        if depthFootprint && reuseDepthQuad{z=quadDepth(quad,x,y);}else{z=component(fetch(x,y),3);}
        let dz=subf(depth,ext(4,z));
        let error=divf(dz,tolerance);
        let dn=scale(subf(n,component(sample,3)),8.7);
        var w=scale(falloff(plus(sq(error),sq(dn))),1.2-0.108*r);
        if depthFootprint{
            let spread=depthSpread(quad,depth);
            w=branchValue(lit(0.0),w,above(subf(spread,scale(tolerance,4.0)),0.0));
        }
        if guideFootprint{
            // Compare signed guides before interpolation can hide a crease.
            let footprint=alphaQuad(3102,x,y);var mismatch=lit(0.0);var j:i64=0;
            while j<4{
                mismatch=ext2(40,mismatch,ext(4,subf(n,component(footprint,j))));j+=1;
            }
            // Taper only the outer part of the guide range to avoid an abrupt
            // change of support as the surface turns relative to the camera.
            w=mulf(w,sat(scale(subf(lit(0.5),mismatch),8.0)));
        }
        if receiverFilter{w=branchValue(w,lit(0.0),above(component(sample,3),-1.25));}
        result=sum3(result,times3(unpackRay(sample),w));weight=plus(weight,w);
        i+=1;
    }
    let light=times3(result,divf(lit(1.0),weight));
    if receiverFilter{return pathMerge(light,gray(lit(0.0)),end,skip);}
    return light;
}
