// Scalar graph for material evaluation. Components are SPIR-V result IDs.
struct Ray {x:i64,y:i64,z:i64}
fn dp(a:Ray,b:Ray)->i64{return plus(plus(mulf(a.x,b.x),mulf(a.y,b.y)),mulf(a.z,b.z));}
fn norm(a:Ray)->Ray{
    let f=ext(32,plus(dp(a,a),lit(0.00000001)));
    return Ray{x:mulf(f,a.x),y:mulf(f,a.y),z:mulf(f,a.z)};
}
fn sum3(a:Ray,b:Ray)->Ray{return Ray{x:plus(a.x,b.x),y:plus(a.y,b.y),z:plus(a.z,b.z)};}
fn deriv(a:i64,ins:i64)->i64{let id=fresh();op(4,ins);word(3);word(id);word(a);return id;}
fn cross3(a:Ray,b:Ray)->Ray{
    return Ray{x:subf(mulf(a.y,b.z),mulf(a.z,b.y)),y:subf(mulf(a.z,b.x),mulf(a.x,b.z)),z:subf(mulf(a.x,b.y),mulf(a.y,b.x))};
}
fn hash2(x:i64,y:i64)->i64{return ext(10,scale(ext(13,plus(scale(x,13.153),scale(y,77.827))),4375.539));}
fn ease(x:i64)->i64{return mulf(sq(x),subf(lit(3.0),scale(x,2.0)));}
fn field(x:i64,y:i64)->i64{
    let i=ext(8,x);let j=ext(8,y);let u=ease(ext(10,x));let v=ease(ext(10,y));
    let p=plus(i,lit(1.0));let q=plus(j,lit(1.0));
    return blend(blend(hash2(i,j),hash2(p,j),u),blend(hash2(i,q),hash2(p,q),u),v);
}
fn falloff(a:i64)->i64{return divf(lit(1.0),plus(lit(1.0),a));}
fn shade()->i64{
    let param=pushRow(4);let lamp=pushRow(5);let bolt=pushRow(6);
    let t=component(param,3);
    let x=component(23,0);let y=component(23,1);let z=component(23,2);
    let eye=Ray{x:subf(component(param,0),x),y:subf(component(param,1),y),z:subf(component(param,2),z)};
    let view=norm(eye);let distance=ext(31,dp(eye,eye));
    let u=plus(x,scale(z,0.719));let v=plus(y,scale(z,0.933));
    let mode=component(22,3);let amount=component(22,2);
    let tex=field(scale(u,3.8),scale(v,3.8));
    let grainA=field(scale(u,37.0),scale(v,37.0));
    var wear=grainA;
    if settings[3]>0{wear=blend(grainA,field(scale(u,111.0),scale(v,111.0)),lit(0.48));}
    let pattern=plus(scale(tex,0.55),scale(wear,0.45));
    let dx=Ray{x:deriv(x,207),y:deriv(y,207),z:deriv(z,207)};
    let dy=Ray{x:deriv(x,208),y:deriv(y,208),z:deriv(z,208)};
    let n=norm(cross3(dx,dy));
    let sign=ext(6,dp(n,view));
    let bump=scale(amount,0.65);
    let normal=norm(Ray{x:plus(mulf(n.x,sign),mulf(bump,subf(grainA,lit(0.5)))),y:plus(mulf(n.y,sign),mulf(bump,subf(wear,lit(0.5)))),z:plus(mulf(n.z,sign),mulf(bump,subf(pattern,lit(0.5))))});
    let metal=sat(mulf(sat(scale(subf(amount,lit(0.2)),10.0)),plus(lit(0.42),scale(tex,0.55))));
    let rough=plus(lit(0.18),plus(scale(pattern,0.32),scale(inv(metal),0.29)));
    let texU=scale(component(22,0),0.05555556);let texV=scale(component(22,1),0.05555556);
    let barbs=ext(13,plus(scale(texV,163.0),scale(ext(4,texU),19.0)));
    let plume=scale(plus(lit(1.0),scale(barbs,0.16)),1.18);
    let baseTex=plus(lit(0.74),mulf(amount,scale(subf(pattern,lit(0.5)),2.75)));
    let albedo=branchValue(plume,baseTex,above(mode,0.5));
    let l=Ray{x:subf(component(lamp,0),x),y:subf(component(lamp,1),y),z:subf(component(lamp,2),z)};
    let s=Ray{x:subf(component(bolt,0),x),y:subf(component(bolt,1),y),z:subf(component(bolt,2),z)};
    let light=norm(l);let h=norm(sum3(view,light));
    let nl=sat(dp(normal,light));let nv=sat(dp(normal,view));let nh=sat(dp(normal,h));
    let a2=sq(sq(rough));let k=scale(sq(plus(rough,lit(1.0))),0.125);
    let distribution=divf(a2,plus(lit(0.0001),scale(sq(plus(mulf(sq(nh),subf(a2,lit(1.0))),lit(1.0))),3.14159)));
    let vis=divf(lit(0.25),mulf(blend(nv,lit(1.0),k),blend(nl,lit(1.0),k)));
    let fresnel=ext2(26,inv(sat(dp(view,h))),lit(5.0));
    let warm=mulf(component(lamp,3),falloff(scale(dp(l,l),0.38)));
    let arc=mulf(component(bolt,3),falloff(scale(dp(s,s),0.9)));
    let lava=falloff(plus(scale(sq(subf(ext(4,x),lit(3.55))),1.7),scale(sq(y),0.55)));
    let key=sat(dp(normal,Ray{x:lit(-0.49),y:lit(0.75),z:lit(-0.43)}));
    var shadow=lit(1.0);
    if settings[4]>0{
        let d=plus(sq(plus(l.x,scale(l.y,0.32))),scale(sq(l.z),1.6));
        let penumbra=0.85+0.38*(settings[4] as f64);
        shadow=inv(scale(mulf(sat(scale(subf(l.y,lit(0.52)),2.0)),falloff(scale(sq(d),penumbra))),0.91));
    }
    let floorN=mulf(sq(normal.y),sat(subf(lit(1.0),y)));
    var reflection=lit(0.0);
    if settings[5]>0{
        let rx=subf(scale(mulf(normal.x,nv),2.0),view.x);
        let ry=subf(scale(mulf(normal.y,nv),2.0),view.y);
        let reflected=plus(x,mulf(rx,divf(lit(3.0),plus(ext(4,ry),lit(0.12)))));
        let band=subf(ext(4,reflected),lit(5.45));
        reflection=scale(mulf(mulf(floorN,metal),mulf(inv(nv),falloff(scale(sq(band),4.0)))),0.52*(settings[5] as f64));
    }
    let phase=scale(t,0.33);
    let turbulence=field(plus(scale(x,2.3),phase),plus(scale(z,2.3),scale(tex,1.9)));
    let flow=field(plus(scale(x,6.0),turbulence),plus(scale(z,6.0),scale(phase,1.83)));
    let crust=sat(scale(subf(plus(turbulence,scale(flow,0.42)),lit(0.57)),4.5));
    let molten=plus(lit(0.015),scale(sq(crust),4.8));
    var haze=lit(0.0);
    if settings[6]>0{
        let smoke=field(plus(scale(u,0.45),phase),subf(scale(v,0.52),phase));
        let shaft=falloff(scale(sq(subf(ext(4,plus(x,scale(y,0.41))),lit(3.7))),2.4));
        haze=scale(mulf(plus(lit(0.24),plus(scale(shaft,1.8),smoke)),sat(scale(distance,0.057))),0.065*(settings[6] as f64));
    }
    let fog=inv(ext(27,scale(distance,-0.032)));
    let hot=above(ext2(40,component(21,0),component(21,2)),1.43);
    let ui=above(mode,9.5);let river=above(mode,1.5);
    let tongues=above(mode,2.5);
    let swirl=field(plus(scale(texU,2.27),scale(u,1.52)),subf(scale(texV,2.06),scale(t,3.8)));
    let fuel=plus(subf(inv(texV),scale(ext(4,subf(texU,lit(0.5))),1.45)),scale(subf(swirl,lit(0.51)),1.19));
    let mask=branchValue(lit(1.0),branchValue(fuel,lit(1.0),tongues),ui);
    let alive=above(mask,0.163);let merge=fresh();let kill=fresh();
    op(3,247);word(merge);word(0);op(4,250);word(alive);word(merge);word(kill);
    op(2,248);word(kill);op(1,252);op(2,248);word(merge);
    var rgb:i64[3];var i:i64=0;
    while i<3 {
        var fire:f64=1.0;var cold:f64=0.49;var sky:f64=0.059;var ice:f64=0.14;
        if i==1{fire=0.194;cold=0.71;sky=0.073;ice=0.75;}
        if i==2{fire=0.029;cold=1.0;sky=0.108;ice=1.0;}
        let src=component(21,i);
        let base=sq(mulf(src,albedo));
        let f0=blend(lit(0.042),base,metal);
        let f=blend(f0,lit(1.0),fresnel);
        let spec=mulf(mulf(distribution,vis),f);
        let diffuse=scale(mulf(mulf(inv(f),inv(metal)),base),0.31831);
        let directLight=mulf(mulf(plus(spec,diffuse),nl),scale(warm,fire*6.0));
        let bounce=plus(scale(lava,fire*3.4),scale(arc,ice*3.0));
        let ambient=plus(lit(0.17*cold),scale(key,1.4*cold));
        let rim=scale(mulf(sq(inv(nv)),sat(scale(y,0.63))),0.13*cold);
        let lighting=plus(plus(mulf(base,plus(bounce,mulf(ambient,shadow))),directLight),plus(scale(reflection,fire),rim));
        let litColor=branchValue(scale(sq(src),2.5),lighting,hot);
        let lavaColor=scale(molten,fire);
        var burn=scale(sq(fuel),8.0);if i==1{burn=scale(sq(sq(fuel)),1.43);}if i==2{burn=scale(sq(sq(fuel)),0.112);}
        let world=branchValue(burn,branchValue(lavaColor,litColor,river),tongues);
        let air=plus(lit(sky),scale(haze,cold));
        rgb[i]=branchValue(src,blend(world,air,fog),ui);
        i+=1;
    }
    return vector(rgb[0],rgb[1],rgb[2],branchValue(lit(0.0),distance,ui));
}
