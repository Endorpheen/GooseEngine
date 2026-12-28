// Spatial reconstruction touches the secondary-radiance attachment only.
// No temporal history or resampling of the direct-light image.
var indirectImage:i64=0;
var receiverFilter:bool=true;var transportReceiver:i64=0;
fn indirectAt(u:i64,v:i64)->i64{
    let uv=fresh();op(5,80);word(51);word(uv);word(u);word(v);
    let id=fresh();op(7,88);word(4);word(id);word(3102);word(uv);word(2);word(lit(0.0));return id;
}
fn filterTransport(u:i64,v:i64,depth:i64,dx:i64,dy:i64)->Ray{
    op(4,61);word(53);word(3102);word(3101);
    let guide=indirectAt(u,v);let n=component(guide,3);
    // The projected unit normal is bounded below by -sqrt(1+.44²+.19²).
    // Liquid guides can also be positive coverage or the pool tag 3.
    let end=fresh();let skip=fresh();
    if receiverFilter{pathBranch(above(n,-1.25),end,skip);}
    var result=unpackRay(guide);var weight=lit(1.0);
    var i:i64=0;var taps:i64=8;
    if rayMode==3{taps=20;}
    while i<taps{
        let r=0.46+sqrt(((i as f64)+0.4)/(taps as f64))*4.1;
        let phi=(i as f64)*2.399963;
        let x=plus(u,scale(dx,r*cos(phi)));let y=plus(v,scale(dy,r*sin(phi)));
        let sample=indirectAt(x,y);
        let dz=subf(depth,ext(4,component(fetch(x,y),3)));
        let error=divf(dz,plus(lit(0.026),scale(depth,0.013)));
        let dn=scale(subf(n,component(sample,3)),8.7);
        var w=scale(falloff(plus(sq(error),sq(dn))),1.2-0.108*r);
        if receiverFilter{w=branchValue(w,lit(0.0),above(component(sample,3),-1.25));}
        result=sum3(result,times3(unpackRay(sample),w));weight=plus(weight,w);
        i+=1;
    }
    let light=times3(result,divf(lit(1.0),weight));
    if receiverFilter{return pathMerge(light,gray(lit(0.0)),end,skip);}
    return light;
}
