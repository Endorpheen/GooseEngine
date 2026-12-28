// A premultiplied shallow-water pass preserves opaque depth and guide data.
var runoffPass:bool=false;var runoffLayout:i64=0;var runoffPipe:i64=0;
var fullRunoff:bool=false;var fullLayout:i64=0;var fullPipe:i64=0;
var runoffStart:i64=0;var shoreStart:i64=0;var runoffEnd:i64=0;
var prefillWater:bool=true;
var waterAlpha:i64=0;
fn blendShore(p:Ray,light:Ray,ice:i64)->i64{
    let depth=component(22,1);
    let earth=field(scale(p.x,1.63),scale(p.z,1.63));let sand=field(scale(p.x,8.21),scale(p.z,8.21));
    let bank=plus(lit(0.0025),plus(scale(earth,0.006),scale(sand,0.0025)));
    let coverage=ease(sat(scale(subf(depth,bank),78.0)));
    let glint=mulf(mulf(coverage,inv(coverage)),plus(lit(0.032),scale(ice,0.14)));
    let rgb=sum3(times3(light,coverage),gray(glint));
    indirectWater=times3(indirectWater,coverage);waterAlpha=coverage;
    return vector(rgb.x,rgb.y,rgb.z,coverage);
}
// Impact positions and ages match the ballistic splashes emitted below.
fn runoffNormal(n:Ray,p:Ray,t:i64)->Ray{
    let x=ext(8,p.x);let z=ext(8,p.z);
    let seed=ext(10,plus(scale(x,0.3125),scale(z,0.1328125)));
    var clock=t;if shadowed(){clock=component(lightRow(44),0);}
    let age=ext(10,plus(scale(clock,1.25),seed));
    let dx=subf(ext(10,p.x),plus(lit(0.31),scale(seed,0.38)));
    let dz=subf(ext(10,p.z),subf(lit(0.675),scale(seed,0.35)));
    let r=ext(31,plus(plus(sq(dx),sq(dz)),lit(0.00001)));
    let front=subf(r,scale(age,0.64));
    let phase=scale(front,106.0);
    let envelope=mulf(sq(inv(age)),ext(27,scale(sq(front),-112.0)));
    var intensity=lit(0.0);
    if shadowed(){intensity=component(lightRow(44),1);}
    let slope=divf(mulf(mulf(intensity,inv(component(22,0))),scale(mulf(envelope,ext(13,phase)),0.067)),r);
    return norm(sum3(n,Ray{x:mulf(dx,slope),y:lit(0.0),z:mulf(dz,slope)}));
}
var impactTime:f64=0.0;
fn rainSplashes(t:f64){
    impactTime=t;
    if !watershed || rainRate<0.08 || runoffIce>0.96{return;}
    var i:i64= -10;while i<=10{
        var j:i64= -10;while j<=10{
            let x=floor(eyeX)+(i as f64);let z=floor(eyeZ)+(j as f64);j+=1;
            let source=x*0.3125+z*0.1328125;let seed=source-floor(source);
            let u=x+0.31+seed*0.38;let v=z+0.675-seed*0.35;
            if v<60.0{continue;}let water=runoffColumn(u,v);if water.depth<0.019{continue;}
            let age=t*1.25+seed-floor(t*1.25+seed);
            if age>0.21 && age<0.91{continue;}
            let y=water.level;
            material(0.68,0.826,0.96,0.23);
            if age>=0.91{
                let h=y+(1.0-age)*8.0;
                meshTriangle(u-0.007,h,v,u+0.007,h,v,u,h+0.12,v+0.01);
            }else{
                let s=age*0.8;var k:i64=0;while k<5{
                    let a=(k as f64)*1.256637061+seed*6.28;
                    let h=y+s*((0.71+0.62*noise(a,seed))-4.905*s);
                    let px=u+cos(a)*s*0.82;let pz=v+sin(a)*s*0.82;
                    meshTriangle(px-0.007,h,pz,px+0.007,h,pz,px,h+0.018,pz+0.011);
                    k+=1;
                }
            }
        }
        i+=1;
    }
}
