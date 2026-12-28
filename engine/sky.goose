// The same orbital basis drives the projection of each depth map, the
// visible disc, direct irradiation and the highlight on glossy surfaces.
var sunMap:i64[3];var sunFrame:i64[3];var solarTime:f64=0.0;
var skyInitialized:bool=false;var lastSky:bool=false;
fn pathShift(b:f64)->f64{
    if b< -0.3{return -0.247;}if b< -0.08{return 0.26;}if b>0.32{return 0.21;}if b>0.14{return -0.28;}return 0.0;
}
fn declination(i:i64)->f64{
    if i==0{return -0.331;}if i==1{return 0.032;}return 0.366;
}
fn solarRow(index:i64,x:f64,y:f64,z:f64,offset:f64){
    let target=lightMatrix+16*index;floatAt(target,x);floatAt(target+4,y);floatAt(target+8,z);
    var cx:f64=64.0;var cz:f64=40.0;if eyeZ>56.0{cx=floor(eyeX*0.25)*4.0;cz=floor(eyeZ*0.25)*4.0;}
    sunAxes[index]=joint(x,y,z);sunOffsets[index]=offset-x*cx-y*7.0-z*cz;
    floatAt(target+12,offset-x*cx-y*7.0-z*cz);
}
fn solarProjection(i:i64,t:f64){
    let base=(t-30.0*floor(t/30.0))*0.10471975512;let b=declination(i);
    let a=base+pathShift(b)*sin(base);
    let u=cos(a);let v=sin(a);let c=cos(b);let s=sin(b);
    solarRow(0,-v/36.0,u/36.0,0.0,0.0);
    solarRow(1,-s*u/36.0,-s*v/36.0,c/36.0,0.0);
    solarRow(2,-c*u/88.0,-c*v/88.0,-s/88.0,0.5);
    solarRow(3,0.0,0.0,0.0,1.0);
    if tightPlanes{prepareLightAxes();}
}
fn renderSolarMaps()->bool{
    let activeSky=(eyeZ>59.7 || (eyeX>42.0 && eyeZ>13.0)) && !interiorPass;
    if lastSky && !activeSky{
        clearRecord(lightMatrix,64);floatAt(lightMatrix+36,-0.0625);floatAt(lightMatrix+44,0.875);floatAt(lightMatrix+60,1.0);staticReady=false;
    }
    lastSky=activeSky;
    if !activeSky && skyInitialized{return false;}
    var i:i64=0;if !activeSky{i=1;}
    while i<3{
        wide(lightInfo+24,sunFrame[i]);if activeSky{solarProjection(i,solarTime);}
        beginLight(lightInfo);
        if activeSky{
            solarStatic();
            drawPosed(staticCount+casterSkip,movingEnd,true,false);
        }
        vkCmdEndRenderPass(commands);i+=1;
    }
    wide(lightInfo+24,lightFrame);skyInitialized=true;return activeSky;
}
struct Orbit {dir:Ray,across:Ray,up:Ray}
fn orbit(t:i64,b:f64)->Orbit{
    let base=scale(ext(10,scale(t,1.0/30.0)),3.141592654);
    let a=plus(base,scale(ext(13,base),pathShift(b)));let u=ext(14,a);let v=ext(13,a);
    let c=cos(b);let s=sin(b);
    return Orbit{dir:Ray{x:scale(u,c),y:scale(v,c),z:lit(s)},across:Ray{x:scale(v,-1.0),y:u,z:lit(0.0)},up:Ray{x:scale(u,-s),y:scale(v,-s),z:lit(c)}};
}
fn solarTap(i:i64,u:i64,v:i64,ref:i64)->i64{
    if !shadowed(){return lit(1.0);}
    var source:i64=56;if i>0{source=3162+i;}
    let uv=fresh();op(5,80);word(51);word(uv);word(u);word(v);
    let value=fresh();op(8,90);word(3);word(value);word(source);word(uv);word(ref);word(2);word(lit(0.0));return value;
}
fn sunVisibility(i:i64,p:Ray,o:Orbit,bias:f64,soft:bool)->i64{
    if !shadowed(){return lit(1.0);}
    let u=plus(lit(0.5),scale(dp(p,o.across),1.0/72.0));let v=plus(lit(0.5),scale(dp(p,o.up),1.0/72.0));
    let ref=subf(lit(0.5-bias),scale(dp(p,o.dir),1.0/88.0));
    if !soft{return solarTap(i,u,v,ref);}
    let r=0.98/(lightSize as f64);
    return scale(plus(plus(solarTap(i,plus(u,lit(r)),v,ref),solarTap(i,subf(u,lit(r)),v,ref)),plus(solarTap(i,u,plus(v,lit(r)),ref),solarTap(i,u,subf(v,lit(r)),ref))),0.25);
}
fn orbitalDay(t:i64)->i64{return ext(13,scale(t,0.10471975512));}
fn discRadius(i:i64)->f64{if i==0{return 0.091;}if i==1{return 0.126;}return 0.068;}
fn sunSpectrum(i:i64)->Ray{
    if i==0{return Ray{x:lit(1.78),y:lit(0.62),z:lit(0.23)};}
    if i==1{return Ray{x:lit(1.56),y:lit(1.42),z:lit(1.14)};}
    return Ray{x:lit(0.34),y:lit(0.81),z:lit(1.41)};
}
fn eclipseOffset(t:i64)->i64{return scale(subf(ext(10,scale(t,1.0/60.0)),lit(0.25)),5.4);}
fn eclipsePower(t:i64)->i64{return plus(lit(0.024),scale(sat(scale(ext(4,eclipseOffset(t)),4.36)),0.976));}
fn atmosphericLight(t:i64,i:i64)->Ray{
    let cycle=orbitalDay(t);let day=sat(scale(cycle,4.2));let night=sat(scale(cycle,-3.9));
    let warm=sat(scale(cycle,1.68));
    var strength=day;if i==1{strength=mulf(day,eclipsePower(t));}
    let daylight=product(sunSpectrum(i),Ray{x:lit(1.0),y:plus(lit(0.31),scale(warm,0.69)),z:plus(lit(0.11),scale(warm,0.89))});
    return sum3(times3(daylight,strength),times3(Ray{x:lit(0.123),y:lit(0.216),z:lit(0.421)},night));
}
fn moonAngle(i:i64)->f64{
    if i<3{return declination(i);}if i==3{return -0.155;}return 0.196;
}
fn discMask(d:i64,r:f64)->i64{return sat(scale(subf(lit(r*r),d),360.0/r));}
fn celestialDome(ray:Ray,t:i64)->Ray{
    let cycle=orbitalDay(t);let sunBlend=sat(plus(lit(0.5),scale(cycle,4.36)));
    let day=sat(scale(cycle,2.1));let night=sat(scale(cycle,-3.4));
    let horizon=ext(27,scale(sat(ray.y),-3.68));
    let projection=divf(lit(1.0),plus(lit(1.0),ext(4,ray.y)));
    let x=mulf(ray.x,projection);let z=mulf(ray.z,projection);
    // Rotate the star field without temporal resampling.
    let a=scale(t,0.10471975512);let ca=ext(14,a);let sa=ext(13,a);
    let u=subf(mulf(x,ca),mulf(z,sa));let v=plus(mulf(z,ca),mulf(x,sa));
    let gas=field(scale(u,6.1),scale(v,6.1));
    let filaments=field(plus(scale(u,24.0),gas),scale(v,24.0));
    let lane=plus(plus(v,scale(u,0.54)),scale(subf(gas,lit(0.51)),0.29));
    let nebula=mulf(falloff(scale(sq(lane),43.0)),sq(plus(scale(gas,0.74),scale(filaments,0.52))));
    var stars=lit(0.0);var i:i64=0;
    while i<2{
        let k=109.0+89.0*(i as f64);let sx=scale(u,k);let sy=scale(v,k);
        let seed=hash2(ext(8,sx),ext(8,sy));
        let dx=subf(ext(10,sx),plus(lit(0.16),scale(ext(10,scale(seed,15.77)),0.68)));
        let dy=subf(ext(10,sy),plus(lit(0.16),scale(ext(10,scale(seed,27.28)),0.68)));
        let dot=ext(27,scale(plus(sq(dx),sq(dy)),-282.0));
        stars=plus(stars,scale(mulf(dot,sat(scale(subf(seed,lit(0.93)),14.29))),4.8));i+=1;
    }
    let galaxy=Ray{x:plus(lit(0.009),plus(stars,scale(nebula,0.31))),y:plus(lit(0.014),plus(stars,scale(nebula,0.163))),z:plus(lit(0.056),plus(scale(stars,1.27),scale(nebula,0.75)))};
    let blue=Ray{x:plus(lit(0.127),scale(horizon,0.84)),y:plus(lit(0.386),scale(horizon,0.52)),z:plus(lit(0.782),scale(horizon,0.11))};
    let sunset=Ray{x:plus(lit(0.282),scale(horizon,1.71)),y:plus(lit(0.062),scale(horizon,0.36)),z:plus(lit(0.234),scale(horizon,0.052))};
    var light=sum3(times3(galaxy,night),sum3(times3(blue,day),times3(sunset,inv(plus(day,night)))));
    i=0;while i<5{
        let body=orbit(t,moonAngle(i));let axis=diff3(ray,body.dir);let d=dp(axis,axis);
        if i<3{
            let r=discRadius(i);let disc=discMask(d,r);
            let halo=falloff(scale(d,2.2/(r*r)));
            let burn=plus(scale(disc,9.3),scale(halo,2.73));
            light=sum3(light,times3(sunSpectrum(i),mulf(sunBlend,burn)));
            if i==1{
                let dark=diff3(axis,times3(body.across,eclipseOffset(t)));
                let mask=mulf(sunBlend,discMask(dp(dark,dark),0.123));
                light=sum3(times3(light,inv(mask)),times3(gray(lit(0.015)),mask));
            }
        }
        let r=0.055+0.009*((i*3%5) as f64);
        let mask=mulf(discMask(d,r),night);let px=scale(dp(ray,body.across),1.0/r);let py=scale(dp(ray,body.up),1.0/r);
        let pz=ext(31,sat(inv(plus(sq(px),sq(py)))));
        let phase= -1.84+0.91*(i as f64);
        let diffuse=sat(plus(scale(px,sin(phase)),scale(pz,cos(phase))));
        let rock=field(plus(scale(px,9.4),lit((i as f64)*3.69)),scale(py,9.4));
        let albedo=plus(lit(0.39),plus(scale(rock,0.57),scale(filaments,0.17)));
        let lunar=times3(Ray{x:lit(0.96+0.13*(i as f64)),y:lit(1.33),z:lit(2.42-0.27*(i as f64))},mulf(albedo,plus(lit(0.048),diffuse)));
        light=sum3(times3(light,inv(mask)),times3(lunar,mask));i+=1;
    }
    let drift=scale(t,0.019);let wx=plus(scale(x,6.0),drift);let wz=plus(scale(z,6.0),scale(drift,0.43));
    let large=field(wx,wz);let billow=field(plus(scale(wx,2.6),large),scale(wz,2.6));
    let detail=field(plus(scale(wx,8.0),billow),scale(wz,8.0));
    let opacity=scale(sat(scale(subf(plus(large,plus(scale(billow,0.46),scale(detail,0.19))),lit(0.971)),2.93)),0.73);
    let vapor=times3(Ray{x:lit(1.06),y:lit(1.1),z:lit(1.19)},plus(lit(0.048),mulf(sunBlend,plus(scale(billow,0.53),scale(large,0.44)))));
    return sum3(times3(light,inv(opacity)),times3(vapor,opacity));
}
fn skyRegion(eye:Ray)->i64{
    let inside=branchValue(lit(1.0),lit(0.0),above(eye.x,42.0));
    return above(branchValue(lit(1.0),mulf(inside,branchValue(lit(1.0),lit(0.0),above(eye.z,13.0))),above(eye.z,59.7)),0.5);
}
// Irradiance and specular response share the three independently projected
// shadow maps. The same maps gate in-scattering along the visible segment.
fn solarLighting(pos:Ray,n:Ray,view:Ray,rough:i64,eye:Ray,t:i64,leaf:i64,waterDepth:i64,axis:Ray,coatMask:i64)->Ray{
    let camera=unpackRay(pushRow(4));let track=above(camera.z,56.0);
    let center=Ray{x:branchValue(scale(ext(8,scale(camera.x,0.25)),4.0),lit(64.0),track),y:lit(7.0),z:branchValue(scale(ext(8,scale(camera.z,0.25)),4.0),lit(40.0),track)};
    let p=diff3(pos,center);var direct=gray(lit(0.0));var glint=gray(lit(0.0));var mist=gray(lit(0.0));
    let incoming=times3(view,lit(-1.0));let reflection=sum3(incoming,times3(n,scale(dp(view,n),2.0)));
    let power=divf(lit(2.0),plus(sq(sq(rough)),lit(0.0015)));
    let volume=sat(scale(ext(31,dp(eye,eye)),0.039));
    var i:i64=0;while i<3{
        let orbitData=orbit(t,declination(i));let dir=orbitData.dir;var source=atmosphericLight(t,i);
        if waterDepth!=0{source=chooseRay(airSegment(),source,downwelling(source,dir,waterDepth));}
        if inspectPass>=16 && inspectPass<=18 && i!=inspectPass-16{source=gray(lit(0.0));}
        let visible=sunVisibility(i,p,orbitData,0.00073,true);
        let lambert=dp(n,dir);
        let response=plus(sat(lambert),branchValue(scale(sat(scale(lambert,-1.0)),0.68),lit(0.0),leaf));
        direct=sum3(direct,times3(source,mulf(visible,response)));
        if waterDepth!=0{i+=1;continue;}
        let highlight=branchValue(coatSheen(axis,view,dir,sat(dp(n,view))),ext2(26,sat(dp(reflection,dir)),power),coatMask);
        glint=sum3(glint,times3(source,mulf(visible,highlight)));
        if settings[6]>0{
            var at=lit(0.0);var j:i64=0;let taps=2*settings[6];
            while j<taps{
                let q=sum3(p,times3(eye,lit(((j as f64)+0.5)/(taps as f64))));
                at=plus(at,sunVisibility(i,q,orbitData,0.0003,false));j+=1;
            }
            let forward=ext2(26,sat(dp(incoming,dir)),lit(6.0));
            let amount=mulf(volume,mulf(scale(at,1.0/(taps as f64)),plus(lit(0.021),scale(forward,0.148))));
            mist=sum3(mist,times3(source,amount));
        }
        i+=1;
    }
    let night=sat(scale(orbitalDay(t),-3.49));
    while i<5{
        let moon=orbit(t,moonAngle(i));var light=times3(Ray{x:lit(0.12),y:lit(0.163),z:lit(0.29)},night);
        if waterDepth!=0{light=chooseRay(airSegment(),light,downwelling(light,moon.dir,waterDepth));}
        direct=sum3(direct,times3(light,sat(dp(n,moon.dir))));
        if waterDepth!=0{i+=1;continue;}
        let rim=coatSheen(axis,view,moon.dir,sat(dp(n,view)));
        glint=sum3(glint,times3(light,branchValue(rim,ext2(26,sat(dp(reflection,moon.dir)),power),coatMask)));i+=1;
    }
    if waterDepth==0{sunGlints=glint;sunMist=mist;}
    return direct;
}
var sunGlints:Ray;var sunMist:Ray;
fn mergeRGB(a:i64,b:i64,from:i64,other:i64)->i64{
    let id=fresh();op(7,245);word(4);word(id);word(a);word(from);word(b);word(other);return id;
}
fn evaluateSky(pos:Ray,n:Ray,view:Ray,rough:i64,eye:Ray,t:i64,leaf:i64,inside:i64,axis:Ray,coatMask:i64)->Ray{
    let end=fresh();let outside=fresh();pathBranch(inside,end,outside);
    let direct=packRay(solarLighting(pos,n,view,rough,eye,t,leaf,0,axis,coatMask));let glint=packRay(sunGlints);let mist=packRay(sunMist);
    let from=fresh();op(2,249);word(from);op(2,248);word(from);op(2,249);word(end);
    op(2,248);word(outside);let zero=packRay(gray(lit(0.0)));op(2,249);word(end);op(2,248);word(end);
    let rgb=mergeRGB(direct,zero,from,outside);let spec=mergeRGB(glint,zero,from,outside);let fog=mergeRGB(mist,zero,from,outside);
    sunGlints=unpackRay(spec);sunMist=unpackRay(fog);return unpackRay(rgb);
}
fn rayChannel(r:Ray,i:i64)->i64{if i==0{return r.x;}if i==1{return r.y;}return r.z;}
