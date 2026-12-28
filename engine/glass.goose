// Planar, parallel interfaces. Each tint is the bulk transmission at
// normal incidence. The material scalar stores pane thickness in metres.
var paneOptics:bool=false;
var reusePaneHit:bool=true;var paneContact:bool=true;
// A negative travel value denotes a miss. Zero is a valid contact.
struct SurfaceHit {index:i64,travel:i64,lower:i64}
var flushPanes:bool=true;
fn traceFromExit()->bool{return flushPanes && paneContact && contactReflections;}
struct StackExit {slab:Slab,hit:SurfaceHit}
struct Slab {exitPoint:Ray,through:Ray,mirror:Ray,traceExit:i64}
fn paneChannel(f:i64,tint:i64,travel:i64)->Ray{
    let a=ext2(26,sat(tint),travel);
    let pass=divf(mulf(sq(inv(f)),a),ext2(40,lit(0.000001),inv(sq(mulf(f,a)))));
    return Ray{x:pass,y:plus(f,mulf(pass,mulf(f,a))),z:a};
}
fn crossSlab(p:Ray,d:Ray,normal:Ray,tint:Ray,thickness:i64)->Slab{
    let facing=dp(d,normal);let ci=sat(ext(4,facing));
    let n=times3(normal,scale(ext(6,facing),-1.0));
    let eta=lit(1.0/1.48);
    let ct=ext(31,sat(inv(mulf(sq(eta),inv(sq(ci))))));
    let s=mulf(eta,ci);let q=mulf(eta,ct);
    let rs=divf(subf(s,ct),plus(s,ct));
    let rp=divf(subf(ci,q),plus(ci,q));
    let f=scale(plus(sq(rs),sq(rp)),0.5);
    let inside=sum3(times3(d,eta),times3(n,subf(s,ct)));
    let travel=divf(lit(1.0),ct);
    let point=sum3(p,times3(inside,mulf(ext2(40,lit(0.0001),thickness),travel)));
    let r=paneChannel(f,tint.x,travel);let g=paneChannel(f,tint.y,travel);let b=paneChannel(f,tint.z,travel);
    return Slab{exitPoint:point,through:Ray{x:r.x,y:g.x,z:b.x},mirror:Ray{x:r.y,y:g.y,z:b.y},traceExit:lit(1.0)};
}
// Walk additional sheets along the outgoing parallel ray. The terminal
// surface is shaded by the regular path, with its full interaction budget.
fn paneStack(front:Slab,d:Ray)->StackExit{
    let first=packRay(front.exitPoint);let pass=packRay(front.through);
    let entry=fresh();let head=fresh();let body=fresh();let tail=fresh();let done=fresh();
    let point=fresh();let tint=fresh();let nextPoint=fresh();let nextTint=fresh();
    op(2,249);word(entry);op(2,248);word(entry);op(2,249);word(head);op(2,248);word(head);
    op(7,245);word(4);word(point);word(first);word(entry);word(nextPoint);word(tail);
    op(7,245);word(4);word(tint);word(pass);word(entry);word(nextTint);word(tail);
    let layer=component(point,3);let more=above(subf(lit(8.0),layer),0.0);
    op(4,246);word(done);word(tail);word(2);op(4,250);word(more);word(body);word(done);
    op(2,248);word(body);
    let from=unpackRay(point);
    var minimum=0.005;if paneContact && contactReflections{minimum=shadowNear;}
    // crossSlab already advances at least 0.1 mm along the inward normal.
    if traceFromExit(){minimum=0.0;}
    let hit=traceFrom(from,d,lit(88.0),false,minimum);
    let tested=fresh();op(2,249);word(tested);op(2,248);word(tested);
    let test=fresh();op(3,247);word(test);word(0);op(4,250);word(hit);word(test);word(done);
    op(2,248);word(test);
    let index=pathIndex();let materialRow=atVertex(integerOp(128,index,44));
    let a=atVertex(index);var n=unpackRay(a);
    var tag=component(materialRow,3);var depth=component(a,3);
    if !cacheHits{
        let b=unpackRay(atVertex(integerOp(128,index,46)));let c=unpackRay(atVertex(integerOp(128,index,49)));
        n=facetNormal(diff3(b,n),diff3(c,n));
        let attrs=atVertex(integerOp(128,index,45));tag=component(attrs,3);depth=component(attrs,2);
    }
    let distance=intersectionValue(6018,3);
    let pane=above(scale(tag,-1.0),2.5);
    let enter=fresh();op(3,247);word(enter);word(0);op(4,250);word(pane);word(enter);word(done);
    op(2,248);word(enter);
    let p=sum3(from,times3(d,distance));
    let slab=crossSlab(p,d,n,unpackRay(materialRow),depth);
    let next=slab.exitPoint;
    let advanced=vector(next.x,next.y,next.z,plus(layer,lit(1.0)));
    let color=packRay(product(unpackRay(tint),slab.through));
    op(2,249);word(tail);op(2,248);word(tail);
    op(4,83);word(4);word(nextPoint);word(advanced);op(4,83);word(4);word(nextTint);word(color);
    op(2,249);word(head);op(2,248);word(done);
    // At the layer limit or a solid intersection we still need the shaded
    // path. A miss already established the background along this segment.
    let traceExit=fresh();op(9,245);word(3);word(traceExit);
    word(lit(1.0));word(head);word(lit(0.0));word(tested);word(lit(1.0));word(test);
    // Only the solid exit has a committed triangle. At the layer cap a
    // fresh query is necessary. A miss already resolved the background.
    let last=fresh();op(9,245);word(42);word(last);
    word(43);word(head);word(43);word(tested);word(index);word(test);
    let length=fresh();op(9,245);word(3);word(length);
    word(lit(-1.0));word(head);word(lit(-1.0));word(tested);word(distance);word(test);
    let slab=Slab{exitPoint:unpackRay(point),through:unpackRay(tint),mirror:front.mirror,traceExit:traceExit};
    return StackExit{slab:slab,hit:SurfaceHit{index:last,travel:length,lower:0}};
}

// Share one transport body. Ordinary materials execute one iteration.
// A sheet executes a reflection and a transmission at the same path depth.
fn surfacePaths(p:Ray,n:Ray,d:Ray,origin:Ray,dir:Ray,glass:i64,eligible:i64,lamp:Ray,seed:i64,depth:i64,mode:i64,vault:Ray)->Ray{
    let zero=vector(lit(0.0),lit(0.0),lit(0.0),lit(0.0));let white=packRay(gray(lit(1.0)));
    let join=fresh();let solid=fresh();pathBranch(glass,join,solid);
    let front=crossSlab(p,d,n,unpackRay(21),component(22,2));
    let exitData=paneStack(front,d);let stack=exitData.slab;
    let q=stack.exitPoint;
    let point=vector(q.x,q.y,q.z,stack.traceExit);let tint=packRay(stack.through);let r=packRay(front.mirror);
    let pane=fresh();op(2,249);word(pane);op(2,248);word(pane);op(2,249);word(join);
    op(2,248);word(solid);
    op(2,249);word(join);op(2,248);word(join);
    let exitPoint=mergeRGB(point,zero,pane,solid);let through=mergeRGB(tint,zero,pane,solid);
    let mirror=mergeRGB(r,white,pane,solid);
    let terminal=fresh();op(7,245);word(42);word(terminal);word(exitData.hit.index);word(pane);word(43);word(solid);
    let length=fresh();op(7,245);word(3);word(length);word(exitData.hit.travel);word(pane);word(lit(-1.0));word(solid);
    let reflected=norm(sum3(d,times3(n,scale(sat(scale(dp(n,d),-1.0)),2.0))));
    let first=chooseRay(glass,reflected,dir);
    let start=chooseRay(glass,sum3(p,times3(first,lit(0.001))),origin);
    let traceExit=component(exitPoint,3);let count=plus(lit(1.0),traceExit);
    let roof=above(scale(mode,-1.0),3.12);
    let ambient=Ray{x:lit(0.135),y:lit(0.18),z:lit(0.267)};
    let skyColor=chooseRay(roof,vault,ambient);
    let background=times3(product(unpackRay(through),skyColor),inv(traceExit));
    let initial=vector(background.x,background.y,background.z,lit(0.0));
    let head=fresh();let body=fresh();let tail=fresh();let done=fresh();
    let value=fresh();let next=fresh();
    op(2,249);word(head);op(2,248);word(head);
    op(7,245);word(4);word(value);word(initial);word(join);word(next);word(tail);
    let iteration=component(value,3);let more=above(subf(count,iteration),0.0);
    op(4,246);word(done);word(tail);word(2);op(4,250);word(more);word(body);word(done);
    op(2,248);word(body);
    let second=above(iteration,0.5);
    let source=chooseRay(second,unpackRay(exitPoint),start);
    let travel=chooseRay(second,d,first);
    var saved=emptyHit();
    if reusePaneHit && (paneContact || !contactReflections){
        saved=SurfaceHit{index:terminal,travel:branchValue(length,lit(-1.0),second),lower:0};
    }
    // At the stack cap, or with reuse disabled, only transmission starts
    // at the slab exit. Reflection and all later bounces keep their bias.
    if traceFromExit(){saved.lower=branchValue(lit(0.0),lit(shadowNear),second);}
    var light=bouncePath(source,travel,lamp,seed,depth,saved);
    if plumeRays{
        light=reflectPlumes(source,travel,light,above(branchValue(lit(0.0),eligible,second),0.41));
    }
    let sky=above(branchValue(branchValue(reflectionLimit,lit(0.0),roof),lit(0.0),second),87.999);
    let gain=chooseRay(second,unpackRay(through),unpackRay(mirror));
    let sum=sum3(unpackRay(value),product(gain,chooseRay(sky,vault,light)));
    let accumulated=vector(sum.x,sum.y,sum.z,plus(iteration,lit(1.0)));
    op(2,249);word(tail);op(2,248);word(tail);
    op(4,83);word(4);word(next);word(accumulated);
    op(2,249);word(head);op(2,248);word(done);
    return unpackRay(value);
}
