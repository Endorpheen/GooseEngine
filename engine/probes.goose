// Fixed world-space probe lattice. Every probe is retraced for every frame.
// One invocation integrates stratified sphere directions in a structured loop.
var probeGI:bool=false;
var compilingProbes:bool=false;
var probeBuffer:i64=0;
var probeLayout:i64=0;
var probePipe:i64=0;
var probeBarrier:i64=0;
fn asFloat(id:i64)->i64{
    let out=fresh();op(4,112);word(3);word(out);word(id);return out;
}
fn asIndex(id:i64)->i64{
    let out=fresh();op(4,109);word(42);word(out);word(id);return out;
}
fn probePtr(index:i64)->i64{
    let id=fresh();op(6,65);word(3004);word(id);word(3103);word(43);word(index);return id;
}
fn probeShader()->i64{
    compilingProbes=true;serial=64;words=0;literalCount=0;
    word(0x07230203);word(66560);word(0);word(5120);word(0);
    op(2,17);word(1);pathCapabilities();
    op(6,11);word(9);word(0x4c534c47);word(0x6474732e);word(0x3035342e);word(0);
    op(3,14);word(0);word(1);
    op(10,15);word(5);word(10);word(0x6e69616d);word(0);word(14);word(41);word(60);word(3003);word(3103);
    op(6,16);word(10);word(17);word(64);word(1);word(1);
    op(4,71);word(14);word(11);word(28);
    op(3,71);word(38);word(2);
    var i:i64=0;while i<8{op(5,72);word(38);word(i);word(35);word(16*i);i+=1;}
    pathDecorations();
    op(2,19);word(1);op(3,33);word(2);word(1);
    op(3,22);word(3);word(32);op(4,23);word(4);word(3);word(4);
    op(2,20);word(17);op(4,21);word(42);word(32);word(0);
    op(4,23);word(11);word(42);word(3);op(4,32);word(13);word(1);word(11);op(4,59);word(13);word(14);word(1);
    op(10,30);word(38);i=0;while i<8{word(4);i+=1;}
    op(4,32);word(39);word(9);word(38);op(4,32);word(40);word(9);word(4);op(4,59);word(39);word(41);word(9);
    i=0;while i<8{op(4,43);word(42);word(43+i);word(i);i+=1;}
    pathTypes();
    let body=words;words+=4096;
    op(5,54);word(1);word(10);word(0);word(2);op(2,248);word(30);
    op(4,59);word(62);word(63);word(7);op(4,61);word(58);word(3010);word(60);
    op(4,61);word(11);word(15);word(14);op(5,81);word(42);word(16);word(15);word(0);
    let cellID=asFloat(16);
    let layer=ext(8,scale(cellID,1.0/1408.0));
    let z=ext(8,scale(subf(cellID,scale(layer,1408.0)),1.0/32.0));
    let x=scale(ext(10,scale(cellID,1.0/32.0)),32.0);
    let p=Ray{x:subf(scale(x,2.0),lit(31.0)),y:plus(scale(layer,1.4),lit(0.65)),z:subf(scale(z,2.0),lit(43.0))};
    let light=unpackRay(pushRow(5));let blank=packRay(gray(lit(0.0)));
    let head=fresh();let inner=fresh();let cont=fresh();let done=fresh();
    let counter=fresh();let sum=fresh();let next=fresh();let updated=fresh();
    op(2,249);word(head);op(2,248);word(head);
    op(7,245);word(3);word(counter);word(lit(0.0));word(30);word(next);word(cont);
    op(7,245);word(4);word(sum);word(blank);word(30);word(updated);word(cont);
    let condition=above(counter,11.5);
    op(4,246);word(done);word(cont);word(0);op(4,250);word(condition);word(done);word(inner);
    op(2,248);word(inner);
    let y=subf(scale(plus(counter,lit(0.5)),1.0/6.0),lit(1.0));
    let r=ext(31,sat(inv(sq(y))));let phi=plus(scale(counter,2.399963),scale(cellID,0.19));
    let direction=Ray{x:mulf(r,ext(14,phi)),y:y,z:mulf(r,ext(13,phi))};
    let lightRay=bouncePath(p,direction,light,phi,2,emptyHit());
    let sample=packRay(times3(lightRay,lit(1.0/12.0)));
    op(5,129);word(4);word(updated);word(sum);word(sample);
    op(2,249);word(cont);op(2,248);word(cont);op(5,129);word(3);word(next);word(counter);word(lit(1.0));op(2,249);word(head);
    op(2,248);word(done);save4(probePtr(16),sum);op(1,253);op(1,56);
    compilingProbes=false;return finishModule(body);
}
fn initProbes(){
    if !probeGI{return;}
    let out=record(0);let layout=record(30);
    put(layout+20,1);linkAt(layout+24,layout+80);wide(layout+80,rayLayout);
    put(layout+32,1);linkAt(layout+40,layout+48);put(layout+48,32);put(layout+56,128);
    check(vkCreatePipelineLayout(device,addr(layout),0,addr(out)));probeLayout=read64(out);
    let module=probeShader();let cp=record(29);put(cp+24,18);put(cp+44,32);
    wide(cp+48,module);wide(cp+56,cs("main\0"));wide(cp+72,probeLayout);
    check(vkCreateComputePipelines(device,0,1,addr(cp),0,addr(out)));probePipe=read64(out);
    vkDestroyShaderModule(device,module,0);
    probeBarrier=record(46);put(probeBarrier+16,64);put(probeBarrier+20,32);
    puts(cs("Dynamic probe GI 32 x 44 x 8, 12 paths, two bounces\0"));
}
fn updateProbes(){
    if !probeGI{return;}
    vkCmdBindPipeline(commands,1,probePipe);
    vkCmdBindDescriptorSets(commands,1,probeLayout,0,1,addr(raySet),0,0);
    vkCmdPushConstants(commands,probeLayout,32,0,128,addr(matrix));
    vkCmdDispatch(commands,176,1,1);
    vkCmdPipelineBarrier(commands,2048,128,0,1,addr(probeBarrier),0,0,0,0);
}
fn closeProbes(){
    if !probeGI{return;}
    vkDestroyPipeline(device,probePipe,0);vkDestroyPipelineLayout(device,probeLayout,0);vkDestroyBuffer(device,read64(probeBuffer),0);
}
fn lattice(p:Ray,n:Ray)->Ray{
    let point=sum3(p,times3(n,lit(0.36)));
    let x=ext2(37,lit(30.999),ext2(40,lit(0.0),plus(scale(point.x,0.5),lit(15.5))));
    let y=ext2(37,lit(6.999),ext2(40,lit(0.0),scale(subf(point.y,lit(0.65)),1.0/1.4)));
    let z=ext2(37,lit(42.999),ext2(40,lit(0.0),plus(scale(point.z,0.5),lit(21.5))));
    let base=plus(ext(8,x),plus(scale(ext(8,z),32.0),scale(ext(8,y),1408.0)));
    let u=ext(10,x);let v=ext(10,y);let w=ext(10,z);
    var sum=gray(lit(0.0));var i:i64=0;
    var totalWeight=lit(0.0);
    while i<8{
        var a=u;var b=v;var c=w;
        if i%2==0{a=inv(a);}if (i&2)==0{b=inv(b);}if i<4{c=inv(c);}
        let index=asIndex(plus(base,lit(((i%2)+1408*((i/2)%2)+32*(i/4)) as f64)));
        let value=fresh();load4(value,probePtr(index));
        let offset=Ray{x:scale(subf(lit((i%2) as f64),u),2.0),y:scale(subf(lit(((i/2)%2) as f64),v),1.4),z:scale(subf(lit((i/4) as f64),w),2.0)};
        let horizon=sat(scale(plus(dp(n,offset),lit(0.36)),6.0));
        let weight=mulf(mulf(a,b),mulf(c,horizon));totalWeight=plus(totalWeight,weight);
        sum=sum3(sum,times3(unpackRay(value),weight));i+=1;
    }
    return times3(sum,divf(lit(1.0),ext2(40,lit(0.0001),totalWeight)));
}
