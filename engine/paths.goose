// SPV_KHR_ray_query. Geometry is opaque, so traversal commits triangles
// internally. A bounded interval excludes the emitter and origin offsets.
fn pathCapabilities(){
    op(2,17);word(4472);
    op(6,10);word(0x5f565053);word(0x5f52484b);word(0x5f796172);word(0x72657571);word(0x79);
}
fn pathDecorations(){
    op(4,71);word(60);word(34);word(traceSetIndex());op(4,71);word(60);word(33);word(0);
    op(4,71);word(3000);word(6);word(16);
    op(3,71);word(3001);word(2);op(5,72);word(3001);word(0);word(35);word(0);
    op(4,71);word(3003);word(34);word(traceSetIndex());op(4,71);word(3003);word(33);word(1);
    op(3,71);word(3003);word(24);
}
fn pathTypes(){
    op(4,23);word(57);word(3);word(3);
    op(2,5341);word(58);
    op(4,32);word(59);word(0);word(58);op(4,59);word(59);word(60);word(0);
    op(2,4472);word(61);op(4,32);word(62);word(7);word(61);
    op(3,29);word(3000);word(4);op(3,30);word(3001);word(3000);
    op(4,32);word(3002);word(12);word(3001);op(4,59);word(3002);word(3003);word(12);
    op(4,32);word(3004);word(12);word(4);
    op(4,43);word(42);word(3005);word(255);
    op(4,43);word(42);word(3006);word(9);
}
fn rayVector(a:Ray)->i64{
    let id=fresh();op(6,80);word(57);word(id);word(a.x);word(a.y);word(a.z);return id;
}
fn times3(a:Ray,k:i64)->Ray{return Ray{x:mulf(a.x,k),y:mulf(a.y,k),z:mulf(a.z,k)};}
fn trace(origin:Ray,dir:Ray,limit:i64,anyHit:bool)->i64{
    let o=rayVector(origin);let d=rayVector(dir);
    var flags:i64=44;if anyHit{flags=48;}
    op(9,4473);word(63);word(3010);word(flags);word(3005);word(o);word(lit(0.005));word(d);word(limit);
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
fn localVisibility(position:Ray,normal:Ray,toLight:Ray)->i64{
    let origin=sum3(position,times3(normal,lit(0.022)));
    let limit=ext2(40,lit(0.008),subf(ext(31,dp(toLight,toLight)),lit(0.13)));
    let hit=trace(origin,norm(toLight),limit,true);
    return branchValue(lit(0.0),lit(1.0),hit);
}
