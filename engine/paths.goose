// SPV_KHR_ray_query. Closest-hit rays commit triangles internally.
// Lamp segments can override geometry opacity for thin transmission.
fn pathCapabilities(){
    op(2,17);word(4472);
    op(6,10);word(0x5f565053);word(0x5f52484b);word(0x5f796172);word(0x72657571);word(0x79);
}
fn pathDecorations(){
    op(4,71);word(60);word(34);word(traceSetIndex());op(4,71);word(60);word(33);word(0);
    op(4,71);word(3000);word(6);word(16);
    op(3,71);word(3001);word(2);op(5,72);word(3001);word(0);word(35);word(0);
    op(4,71);word(3003);word(34);word(traceSetIndex());op(4,71);word(3003);word(33);if cacheHits{word(2);}else{word(1);}
    op(3,71);word(3003);word(24);
    if probeGI{op(4,71);word(3103);word(34);word(traceSetIndex());op(4,71);word(3103);word(33);word(2);}
}
fn pathTypes(){
    op(4,23);word(57);word(3);word(3);
    op(2,5341);word(58);
    op(4,32);word(59);word(0);word(58);op(4,59);word(59);word(60);word(0);
    op(2,4472);word(61);op(4,32);word(62);word(7);word(61);
    op(3,29);word(3000);word(4);op(3,30);word(3001);word(3000);
    op(4,32);word(3002);word(12);word(3001);op(4,59);word(3002);word(3003);word(12);
    op(4,32);word(3004);word(12);word(4);
    op(4,43);word(42);word(3005);word(1);
    op(4,43);word(42);word(3006);word(9);
    if probeGI{op(4,59);word(3002);word(3103);word(12);}
}
fn rayVector(a:Ray)->i64{
    let id=fresh();op(6,80);word(57);word(id);word(a.x);word(a.y);word(a.z);return id;
}
fn times3(a:Ray,k:i64)->Ray{return Ray{x:mulf(a.x,k),y:mulf(a.y,k),z:mulf(a.z,k)};}
fn traceFrom(origin:Ray,dir:Ray,limit:i64,anyHit:bool,minimum:f64)->i64{
    return traceInterval(origin,dir,limit,anyHit,lit(minimum));
}
fn traceInterval(origin:Ray,dir:Ray,limit:i64,anyHit:bool,lower:i64)->i64{
    let o=rayVector(origin);let d=rayVector(dir);
    var flags:i64=44;if anyHit{flags=48;}
    op(9,4473);word(63);word(3010);word(flags);word(3005);word(o);word(lower);word(d);word(limit);
    let header=fresh();let body=fresh();let end=fresh();let proceed=fresh();
    op(2,249);word(header);op(2,248);word(header);
    op(4,4477);word(17);word(proceed);word(63);
    op(4,246);word(end);word(body);word(0);
    op(4,250);word(proceed);word(body);word(end);
    op(2,248);word(body);op(2,249);word(header);
    op(2,248);word(end);
    let kind=fresh();op(5,4479);word(42);word(kind);word(63);word(44);
    let hit=fresh();op(5,170);word(17);word(hit);word(kind);word(44);return hit;
}
var reverseLight:bool=false;
var stopDarkPaths:bool=true;
var glassShadows:bool=false;
// Mask 1 contains triangles only. Expose candidates for the lamp segment,
// accepting the first opaque blocker and accumulating thin-pane throughput.
fn paneVisibility(origin:Ray,dir:Ray,limit:i64,pointSource:bool)->Ray{
    let o=rayVector(origin);let d=rayVector(dir);
    // TerminateOnFirstHit, with NoOpaque only for the reference path.
    var flags:i64=49;if opaqueRanges{flags=47;}
    if clearanceMode{
        var radius=ext(4,component(pushRow(7),2));
        if !pointSource{radius=component(lightRow(asIndex(lit((areaBase/4+4) as f64))),3);}
        let safe=above(subf(radius,limit),1.0);
        flags=fresh();op(6,169);word(42);word(flags);word(safe);word(48);word(47);
    }
    op(9,4473);word(63);word(3010);word(flags);word(3005);word(o);word(lit(segmentNear()));word(d);word(limit);
    let entry=fresh();let head=fresh();let body=fresh();let tail=fresh();let done=fresh();
    let white=packRay(gray(lit(1.0)));let attenuation=fresh();let next=fresh();let more=fresh();
    op(2,249);word(entry);op(2,248);word(entry);op(2,249);word(head);op(2,248);word(head);
    op(7,245);word(4);word(attenuation);word(white);word(entry);word(next);word(tail);
    op(4,4477);word(17);word(more);word(63);
    op(4,246);word(done);word(tail);word(2);op(4,250);word(more);word(body);word(done);
    op(2,248);word(body);
    let inst=fresh();let tri=fresh();
    op(5,6019);word(42);word(inst);word(63);word(43);
    op(5,6023);word(42);word(tri);word(63);word(43);
    let absolute=integerOp(128,inst,tri);
    var index:i64=0;var tag:i64=0;
    if cacheHits{index=integerOp(132,absolute,45);tag=atVertex(integerOp(128,index,44));}
    else{index=integerOp(132,absolute,3006);tag=atVertex(integerOp(128,index,45));}
    let pane=above(scale(component(tag,3),-1.0),2.5);
    let through=fresh();let blocked=fresh();let merge=fresh();
    op(3,247);word(merge);word(0);op(4,250);word(pane);word(through);word(blocked);
    op(2,248);word(through);
    var paint=tag;var n=unpackRay(atVertex(index));
    if !cacheHits{
        paint=atVertex(integerOp(128,index,44));
        let b=unpackRay(atVertex(integerOp(128,index,46)));let c=unpackRay(atVertex(integerOp(128,index,49)));
        n=facetNormal(diff3(b,n),diff3(c,n));
    }
    let cosine=sat(ext(4,dp(n,dir)));
    let transmission=scale(inv(ext2(26,inv(cosine),lit(5.0))),0.96254);
    let tint=Ray{x:sat(component(paint,0)),y:sat(component(paint,1)),z:sat(component(paint,2))};
    let light=packRay(times3(product(unpackRay(attenuation),tint),transmission));
    op(2,249);word(merge);op(2,248);word(blocked);
    op(2,4476);word(63);
    let black=packRay(gray(lit(0.0)));op(2,249);word(merge);
    op(2,248);word(merge);let carried=mergeRGB(light,black,through,blocked);
    op(2,249);word(tail);op(2,248);word(tail);op(4,83);word(4);word(next);word(carried);
    op(2,249);word(head);op(2,248);word(done);
    if opaqueRanges{
        let kind=intersectionValue(4479,42);
        let hit=fresh();op(5,170);word(17);word(hit);word(kind);word(44);
        return chooseRay(hit,gray(lit(0.0)),unpackRay(attenuation));
    }
    return unpackRay(attenuation);
}
const shadowNear:f64=0.00008;
var contactSegments:bool=true;
var contactReflections:bool=true;
const contactScale:f64=0.00000095367431640625;
fn contactBias(projected:f64)->f64{return 0.00003+contactScale*projected;}
fn segmentNear()->f64{if contactSegments{return shadowNear;}return 0.005;}
// Bound the offset by the position components projected on the geometric
// normal. A large translation parallel to a wall must not detach its shadow.
fn surfaceOffset(p:Ray,n:Ray)->Ray{
    let projected=plus(plus(ext(4,mulf(p.x,n.x)),ext(4,mulf(p.y,n.y))),ext(4,mulf(p.z,n.z)));
    return times3(n,plus(lit(contactBias(0.0)),scale(projected,contactScale)));
}
fn localVisibility(position:Ray,normal:Ray,toLight:Ray,secondary:bool,demand:i64,pointSource:bool)->Ray{
    let end=fresh();let back=fresh();
    var offset=times3(normal,lit(0.022));var segment=toLight;
    if contactSegments{
        offset=surfaceOffset(position,normal);
        segment=diff3(toLight,offset);
    }
    let origin=sum3(position,offset);
    var needed=demand;if inspectPass==12{needed=lit(1.0);}
    if wallTest && pointSource && shadowed() && !compilingProbes{
        needed=wallDemand(origin,segment,needed);
    }
    pathBranch(above(needed,0.0),end,back);
    let distance=ext(31,dp(segment,segment));
    var limit=ext2(40,lit(0.008),subf(distance,lit(0.13)));
    var direction=norm(segment);
    if contactSegments{
        limit=ext2(40,lit(shadowNear),subf(distance,lit(0.00025)));
        direction=times3(segment,divf(lit(1.0),ext2(40,distance,lit(0.000001))));
    }
    var source=origin;var travel=direction;
    // Reversing the visibility segment maps t to tMin+tMax-t.
    // Keep camera-visible shadows in their original direction for edge precision.
    if reverseLight && secondary && !compilingProbes{
        let start=sum3(origin,times3(direction,plus(limit,lit(segmentNear()))));
        let longRay=above(limit,24.0);
        source=chooseRay(longRay,start,origin);
        travel=chooseRay(longRay,times3(direction,lit(-1.0)),direction);
    }
    var visible=gray(lit(1.0));
    if glassShadows{visible=paneVisibility(source,travel,limit,pointSource);}
    else{visible=gray(branchValue(lit(0.0),lit(1.0),traceFrom(source,travel,limit,true,segmentNear())));}
    if contactSegments{visible=chooseRay(above(distance,shadowNear+0.00025),visible,gray(lit(1.0)));}
    return pathMerge(visible,gray(lit(0.0)),end,back);
}
fn chooseRay(condition:i64,a:Ray,b:Ray)->Ray{
    return Ray{x:branchValue(a.x,b.x,condition),y:branchValue(a.y,b.y,condition),z:branchValue(a.z,b.z,condition)};
}
fn product(a:Ray,b:Ray)->Ray{return Ray{x:mulf(a.x,b.x),y:mulf(a.y,b.y),z:mulf(a.z,b.z)};}
fn diff3(a:Ray,b:Ray)->Ray{return Ray{x:subf(a.x,b.x),y:subf(a.y,b.y),z:subf(a.z,b.z)};}
fn gray(a:i64)->Ray{return Ray{x:a,y:a,z:a};}
fn unpackRay(a:i64)->Ray{return Ray{x:component(a,0),y:component(a,1),z:component(a,2)};}
fn packRay(a:Ray)->i64{return vector(a.x,a.y,a.z,lit(1.0));}
fn integerOp(ins:i64,a:i64,b:i64)->i64{
    let id=fresh();op(5,ins);word(42);word(id);word(a);word(b);return id;
}
fn atVertex(index:i64)->i64{
    let p=fresh();op(6,65);word(3004);word(p);word(3003);word(43);word(index);
    let id=fresh();load4(id,p);return id;
}
fn intersectionValue(ins:i64,ty:i64)->i64{
    let id=fresh();op(5,ins);word(ty);word(id);word(63);word(44);return id;
}
fn pathIndex()->i64{
    let inst=intersectionValue(6019,42);
    let tri=intersectionValue(6023,42);
    let absolute=integerOp(128,inst,tri);
    if cacheHits{return integerOp(132,absolute,45);}
    return integerOp(132,absolute,3006);
}
fn surfaceDirection(n:Ray,incoming:Ray,rough:i64,mode:i64,xi:i64,rand:i64)->Ray{
    let s=subf(scale(xi,2.0),lit(1.0));let r=ext(31,sat(inv(sq(s))));
    let phi=scale(rand,6.283185307);
    let sphere=Ray{x:mulf(r,ext(14,phi)),y:s,z:mulf(r,ext(13,phi))};
    let cosI=sat(scale(dp(incoming,n),-1.0));
    let reflected=sum3(incoming,times3(n,scale(cosI,2.0)));
    let gloss=norm(sum3(reflected,times3(sphere,scale(sq(rough),0.38))));
    let diffuse=norm(sum3(n,sphere));
    let eta=lit(0.675675676);
    let cosT=ext(31,sat(inv(mulf(sq(eta),inv(sq(cosI))))));
    let bent=sum3(times3(incoming,eta),times3(n,subf(mulf(eta,cosI),cosT)));
    let glass=above(scale(mode,-1.0),2.5);
    let d=chooseRay(above(rough,0.51),diffuse,gloss);
    return chooseRay(glass,bent,d);
}
fn pathMerge(value:Ray,other:Ray,end:i64,miss:i64)->Ray{
    return mergeSurface(value,other,end,miss,0);
}
fn mergeSurface(value:Ray,other:Ray,end:i64,miss:i64,extent:i64)->Ray{
    var id:i64=0;if extent!=0{id=vector(value.x,value.y,value.z,extent);}else{id=packRay(value);}
    let exitHit=fresh();
    op(2,249);word(exitHit);op(2,248);word(exitHit);op(2,249);word(end);
    op(2,248);word(miss);
    var ambient:i64=0;if extent!=0{ambient=vector(other.x,other.y,other.z,lit(88.0));}else{ambient=packRay(other);}
    op(2,249);word(end);
    op(2,248);word(end);let result=fresh();op(7,245);word(4);word(result);word(id);word(exitHit);word(ambient);word(miss);
    if extent!=0{reflectionLimit=component(result,3);}
    return unpackRay(result);
}
fn pathBranch(hit:i64,end:i64,miss:i64){
    let yes=fresh();op(3,247);word(end);word(0);op(4,250);word(hit);word(yes);word(miss);op(2,248);word(yes);
}
// At each committed intersection sample a local emitter and a continuation
// direction. Cosine-weighted diffuse sampling cancels the Lambert cosine/pdf.
// Reflection keeps the incident medium. Only transmission crosses the interface.
fn airSegment()->i64{
    let camera=component(pushRow(7),3);
    if waterTransmission{return above(scale(camera,-1.0),0.5);}
    return above(camera,-0.5);
}
// Zero here is a generator sentinel, not a SPIR-V value ID.
fn emptyHit()->SurfaceHit{return SurfaceHit{index:0,travel:0,lower:0};}
fn resolveSurface(p:Ray,d:Ray,lower:i64,saved:SurfaceHit)->SurfaceHit{
    let done=fresh();let query=fresh();
    pathBranch(above(saved.travel,-0.5),done,query);
    let cached=fresh();op(2,249);word(cached);op(2,248);word(cached);op(2,249);word(done);
    op(2,248);word(query);
    let hit=traceInterval(p,d,lit(88.0),false,lower);
    let join=fresh();let miss=fresh();pathBranch(hit,join,miss);
    let index=pathIndex();let t=intersectionValue(6018,3);
    let found=fresh();op(2,249);word(found);op(2,248);word(found);op(2,249);word(join);
    op(2,248);word(miss);op(2,249);word(join);op(2,248);word(join);
    let key=fresh();op(7,245);word(42);word(key);word(index);word(found);word(43);word(miss);
    let distance=fresh();op(7,245);word(3);word(distance);word(t);word(found);word(lit(-1.0));word(miss);
    op(2,249);word(done);op(2,248);word(done);
    let outIndex=fresh();op(7,245);word(42);word(outIndex);word(saved.index);word(cached);word(key);word(join);
    let outT=fresh();op(7,245);word(3);word(outT);word(saved.travel);word(cached);word(distance);word(join);
    return SurfaceHit{index:outIndex,travel:outT,lower:0};
}
recursive fn bouncePath(p:Ray,d:Ray,lamp:Ray,seed:i64,remaining:i64,saved:SurfaceHit)->Ray{
    let primaryLiquid=liquidPass && (remaining==3 || (remaining==1 && rayMode==2));
    var minimum=0.005;
    if contactReflections && !primaryLiquid && !compilingProbes{minimum=shadowNear;}
    if runoffPass && waterTransmission && (remaining==3 || (remaining==1 && rayMode==2)){minimum=0.00025;}
    var lower=lit(minimum);if saved.lower!=0{lower=saved.lower;}
    var hit:i64=0;var index:i64=0;var t:i64=0;
    if saved.travel!=0{
        let surface=resolveSurface(p,d,lower,saved);
        index=surface.index;t=surface.travel;hit=above(t,-0.5);
    }else{hit=traceInterval(p,d,lit(88.0),false,lower);}
    let end=fresh();let miss=fresh();pathBranch(hit,end,miss);
    if saved.travel==0{index=pathIndex();t=intersectionValue(6018,3);}
    let origin=sum3(p,times3(d,t));
    let first=atVertex(index);let info=atVertex(integerOp(128,index,44));let mat=unpackRay(info);
    var raw=unpackRay(first);var tex=component(first,3);var mode=component(info,3);
    if !cacheHits{
        let b=unpackRay(atVertex(integerOp(128,index,46)));let c=unpackRay(atVertex(integerOp(128,index,49)));
        raw=facetNormal(diff3(b,raw),diff3(c,raw));
        let params=atVertex(integerOp(128,index,45));tex=component(params,2);mode=component(params,3);
    }
    let n=times3(raw,ext(6,scale(dp(raw,d),-1.0)));
    var base=Ray{x:sat(sq(mat.x)),y:sat(sq(mat.y)),z:sat(sq(mat.z))};
    if runoffPass && primaryLiquid{
        let ground=above(inv(scale(ext(4,subf(mode,lit(0.245))),92.0)),0.5);
        let bed=times3(forestBed(origin.x,origin.z,ground),branchValue(lit(0.74),lit(1.0),ground));
        base=product(base,product(bed,bed));
    }
    let panel=radianceSurface(mode);
    base=chooseRay(panel,gray(lit(0.0)),base);
    // Test the actual RGB multiplier after material decoding. Hot reflective
    // surfaces still transport light. Do not threshold small contributions.
    let prune=stopDarkPaths && (rayMode==3 || compilingProbes);
    var canScatter:i64=0;
    if prune{canScatter=above(ext2(40,base.x,ext2(40,base.y,base.z)),0.0);}
    let thermal=chooseRay(above(ext2(40,mat.x,mat.z),1.43),times3(product(mat,mat),lit(1.6)),gray(lit(0.0)));
    let emission=chooseRay(panel,mat,thermal);
    let l=diff3(lamp,origin);
    var visibility=gray(lit(1.0));
    if rayMode>=3 || compilingProbes {
        var demand=dp(n,l);
        if prune{demand=branchValue(demand,lit(0.0),canScatter);}
        visibility=localVisibility(origin,n,l,true,demand,true);
    }
    let power=mulf(component(pushRow(5),3),mulf(sat(dp(n,norm(l))),falloff(scale(dp(l,l),0.34))));
    let source=product(visibility,Ray{x:scale(power,1.9),y:scale(power,0.39),z:scale(power,0.058)});
    let env=Ray{x:lit(0.135),y:lit(0.18),z:lit(0.267)};
    var result=sum3(emission,product(base,sum3(source,times3(env,plus(lit(0.38),scale(sat(n.y),0.62))))));
    var continuationLight=gray(lit(0.0));
    if remaining>1{
        let join=fresh();let absorb=fresh();
        if prune{pathBranch(canScatter,join,absorb);}
        let xi=hash2(plus(origin.x,seed),origin.z);
        let rand=hash2(origin.y,plus(origin.z,scale(seed,0.57)));
        let rough=subf(lit(0.93),scale(tex,1.07));
        let next=surfaceDirection(n,d,rough,mode,xi,rand);
        var step=times3(next,lit(0.012));
        if contactReflections && !compilingProbes{
            // Offset toward the outgoing hemisphere, including transmission.
            step=times3(surfaceOffset(origin,n),ext(6,dp(next,n)));
        }
        let point=sum3(origin,step);
        let continuation=bouncePath(point,next,lamp,plus(seed,lit(1.39)),remaining-1,emptyHit());
        continuationLight=product(base,continuation);
        if prune{continuationLight=pathMerge(continuationLight,gray(lit(0.0)),join,absorb);}
        if !liquidPass || remaining!=3{result=sum3(result,continuationLight);}
    }
    if !liquidPass && !compilingProbes && shadowed() && (remaining==3 || (remaining==1 && rayMode==2)){
        let wet=above(inv(scale(ext(4,plus(component(22,2),lit(0.431))),41.0)),0.3);
        let active=above(branchValue(component(lightRow(43),0),lit(0.0),wet),0.5);
        let finishKey=fresh();let passKey=fresh();pathBranch(active,finishKey,passKey);
        let reflectedEye=times3(d,lit(-1.0));
        let left=oneProjector(0,lit(256.0),origin,n,reflectedEye,lit(0.47),base);
        let right=oneProjector(1,lit(257.0),origin,n,reflectedEye,lit(0.47),base);
        let stageBounce=pathMerge(sum3(left,right),gray(lit(0.0)),finishKey,passKey);
        result=sum3(result,stageBounce);
    }
    if runoffPass && primaryLiquid{
        let time=component(pushRow(4),3);let surface=unpackRay(23);
        let leaf=above(inv(scale(ext(4,subf(mode,lit(0.81))),28.0)),0.5);
        let depth=ext2(40,lit(0.0),subf(surface.y,origin.y));
        let solar=solarLighting(origin,n,d,lit(1.0),d,time,leaf,depth,n,0);
        var weather=gray(lit(0.0));
        if shadowed(){
            let row=lightRow(43);
            weather=Ray{x:component(row,1),y:component(row,2),z:component(row,3)};
        }
        let daylight=sat(scale(orbitalDay(time),3.0));
        let fill=plus(lit(0.123),scale(daylight,0.145));
        let cold=Ray{x:lit(0.49),y:lit(0.71),z:lit(1.0)};
        let flash=times3(cold,mulf(weather.z,sat(plus(lit(0.32),scale(n.y,0.68)))));
        let sky=sum3(times3(solar,lit(0.72)),times3(env,fill));
        let incident=sum3(times3(sky,inv(scale(weather.y,0.21))),flash);
        let air=airSegment();
        let flux=causticFlux(origin.x,origin.z,time,depth);
        let below=times3(incident,plus(lit(0.42),scale(flux,0.58)));
        let incoming=chooseRay(air,incident,below);
        let diffuse=times3(base,inv(scale(weather.y,0.24)));
        let light=sum3(emission,product(diffuse,sum3(source,incoming)));
        let trans=airThroughput(t,outdoorExtinction(origin.y,surface.y),weather.x,weather.y);
        let mist=times3(sum3(gray(lit(0.167)),times3(cold,lit(0.29))),plus(lit(0.093),scale(daylight,0.98)));
        let litAir=sum3(times3(light,trans),times3(mist,inv(trans)));
        let scatter=medium(gray(lit(0.0)),t);let attenuation=waterThroughput(t);
        let wet=sum3(product(light,attenuation),product(scatter,incident));
        result=chooseRay(air,litAir,wet);
        if remaining==3{
            let tail=times3(continuationLight,fill);
            continuationLight=chooseRay(air,times3(tail,trans),product(tail,attenuation));
        }
    }else if primaryLiquid{
        let air=airSegment();
        let skyWeight=plus(lit(0.37),scale(sat(n.y),0.42));
        let litAir=sum3(result,times3(base,skyWeight));
        let flux=causticFlux(origin.x,origin.z,component(pushRow(4),3),subf(component(23,1),origin.y));
        let light=sum3(result,times3(base,plus(lit(0.21),scale(flux,0.29))));
        result=chooseRay(air,litAir,medium(light,t));
        if remaining==3{continuationLight=chooseRay(air,continuationLight,diff3(medium(continuationLight,t),medium(gray(lit(0.0)),t)));}
    }
    let skyMiss=runoffPass && primaryLiquid;
    // Carry the first solid distance in the unused component of the merge.
    var extent:i64=0;
    if (plumeRays || paneOptics) && !waterTransmission && (remaining==3 || (remaining==1 && rayMode==2)){extent=t;}
    if liquidPass && (remaining==3 || skyMiss){return waterMerge(result,env,continuationLight,end,miss,d,skyMiss,extent);}
    return mergeSurface(result,env,end,miss,extent);
}
fn transport(position:Ray,n:Ray,geometric:Ray,view:Ray,rough:i64,mode:i64,metal:i64,lamp:Ray,vault:Ray)->Ray{
    let pixel=component(pushRow(7),3);
    let u=plus(position.x,scale(position.z,0.823));
    let v=plus(position.y,scale(position.z,0.361));
    let xi=hash2(plus(u,pixel),v);let rand=hash2(plus(v,pixel),scale(u,2.304));
    var glass=above(scale(mode,-1.0),2.5);if rigidMaterials{glass=above(lit(0.0),0.5);}
    let wet=above(inv(scale(ext(4,plus(component(22,2),lit(0.431))),41.0)),0.3);
    let soil=above(inv(scale(ext(4,subf(mode,lit(0.245))),92.0)),0.5);
    let pool=above(branchValue(component(22,0),lit(0.0),soil),0.01);
    var eligible=branchValue(lit(1.0),branchValue(lit(1.0),branchValue(lit(1.0),metal,wet),pool),glass);
    if rigidMaterials{eligible=metal;}
    var flag=above(eligible,0.41);
    if rayMode>=3{flag=above(scale(mode,-1.0),-1.49);}
    if inspectPass!=13{
        let hot=above(ext2(40,component(21,0),component(21,2)),1.43);
        let keep=branchValue(lit(1.0),lit(0.0),flag);
        flag=above(branchValue(lit(0.0),branchValue(lit(0.0),keep,hot),radianceSurface(mode)),0.5);
    }
    let sky=above(scale(mode,-1.0),3.29);
    flag=above(branchValue(lit(0.0),branchValue(lit(1.0),lit(0.0),flag),sky),0.5);
    transportReceiver=flag;
    let end=fresh();let miss=fresh();pathBranch(flag,end,miss);
    var depth:i64=1;if rayMode>=3{depth=3;}
    let incoming=times3(view,lit(-1.0));
    let sampled=surfaceDirection(n,incoming,rough,mode,xi,rand);
    let gn=times3(geometric,ext(6,dp(geometric,view)));
    let correction=times3(gn,scale(ext2(37,lit(0.0),dp(sampled,gn)),2.0));
    let out=chooseRay(glass,sampled,diff3(sampled,correction));
    var bias=times3(chooseRay(glass,out,gn),lit(0.014));
    if contactReflections{bias=chooseRay(glass,bias,surfaceOffset(position,gn));}
    let from=sum3(position,bias);
    if paneOptics{
        let energy=surfacePaths(position,n,incoming,from,out,glass,eligible,lamp,xi,depth,mode,vault);
        return pathMerge(energy,gray(lit(0.0)),end,miss);
    }
    var e=bouncePath(from,out,lamp,xi,depth,emptyHit());
    if plumeRays{
        let reflective=branchValue(lit(0.0),eligible,glass);
        e=reflectPlumes(from,out,e,above(reflective,0.41));
    }
    return pathMerge(e,gray(lit(0.0)),end,miss);
}
