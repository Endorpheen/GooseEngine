// Two float4 records per triangle. The same normal and material evaluation
// previously ran at every secondary hit. The static prefix is filled once.
var cacheHits:bool=false;
// Scene vertices rotate between host frame slots. The GPU finishes reading
// the hit table before the next submission writes it, so its dynamic rows
// can use logical vertex addresses shared by both slots.
var compactHits:bool=false;var lastHitOutput:i64[40];
fn hitTriangle(vertex:i64,slotOffset:i64)->i64{
    if compactHits{return (vertex-slotOffset)/3;}
    return vertex/3;
}
fn rememberHitLayout(){
    var i:i64=0;while i<reuseLimit{
        lastHitOutput[i]= -1;
        if i<jobCount{
            let job=skinJobs[..][i];let logical=job.output-dynamicBase;
            if logical+job.count<=movingEnd{lastHitOutput[i]=logical;}
        }
        i+=1;
    }
}
var hitBuffer:i64=0;
var hitPipe:i64=0;
var hitLayout:i64=0;
var hitSync:i64=0;
var hitParams:i64=0;
fn buildRecordShader(skinning:bool)->i64{
    serial=64;words=0;literalCount=0;
    word(0x07230203);word(66304);word(0);word(5120);word(0);
    op(2,17);word(1);
    op(6,11);word(9);word(0x4c534c47);word(0x6474732e);word(0x3035342e);word(0);
    op(3,14);word(0);word(1);
    op(6,15);word(5);word(10);word(0x6e69616d);word(0);word(14);
    op(6,16);word(10);word(17);word(64);word(1);word(1);
    op(4,71);word(14);word(11);word(28);
    op(3,71);word(38);word(2);
    op(5,72);word(38);word(0);word(35);word(0);
    if skinning && batchSkin{op(5,72);word(38);word(1);word(35);word(16);}
    op(4,71);word(3000);word(6);word(16);
    op(3,71);word(3001);word(2);op(5,72);word(3001);word(0);word(35);word(0);
    op(4,71);word(3003);word(34);word(0);op(4,71);word(3003);word(33);word(1);
    op(4,71);word(3103);word(34);word(0);op(4,71);word(3103);word(33);word(2);
    op(2,19);word(1);op(3,33);word(2);word(1);op(3,22);word(3);word(32);
    op(4,23);word(4);word(3);word(4);op(2,20);word(17);op(4,21);word(42);word(32);word(0);
    op(4,23);word(11);word(42);word(3);op(4,32);word(13);word(1);word(11);op(4,59);word(13);word(14);word(1);
    if skinning && batchSkin{op(4,30);word(38);word(4);word(4);}else{op(3,30);word(38);word(4);}
    op(4,32);word(39);word(9);word(38);
    op(4,32);word(40);word(9);word(4);op(4,59);word(39);word(41);word(9);
    var i:i64=0;while i<8{op(4,43);word(42);word(43+i);word(i);i+=1;}
    op(4,43);word(42);word(3006);word(9);
    op(3,29);word(3000);word(4);op(3,30);word(3001);word(3000);
    op(4,32);word(3002);word(12);word(3001);op(4,59);word(3002);word(3003);word(12);
    op(4,59);word(3002);word(3103);word(12);
    op(4,32);word(3004);word(12);word(4);
    let body=words;words+=4096;
    op(5,54);word(1);word(10);word(0);word(2);op(2,248);word(30);
    op(4,61);word(11);word(15);word(14);op(5,81);word(42);word(16);word(15);word(0);
    let params=pushRow(0);
    var lane:i64=16;var row:i64=43;
    if skinning && batchSkin{
        let y=fresh();op(5,81);word(42);word(y);word(15);word(1);row=y;
        if interleaveSkin{
            // Adjacent workgroups read the same 64 bind vertices.
            row=integerOp(194,16,49);
            let local=integerOp(199,16,asIndex(lit(63.0)));
            lane=integerOp(128,integerOp(196,y,49),local);
        }
    }
    let count=asIndex(component(params,1));
    let inside=fresh();op(5,176);word(17);word(inside);word(lane);word(count);
    let done=fresh();let generate=fresh();op(3,247);word(done);word(0);
    op(4,250);word(inside);word(generate);word(done);op(2,248);word(generate);
    if skinning{
        skinKernel(params,lane,row);op(2,249);word(done);op(2,248);word(done);op(1,253);op(1,56);
        return finishModule(body);
    }
    let index=integerOp(128,asIndex(component(params,0)),16);
    let src=integerOp(132,index,3006);
    let target=integerOp(128,asIndex(component(params,2)),16);let dest=integerOp(132,target,45);
    let a=unpackRay(atVertex(src));let b=unpackRay(atVertex(integerOp(128,src,46)));
    let c=unpackRay(atVertex(integerOp(128,src,49)));
    let raw=facetNormal(diff3(b,a),diff3(c,a));
    let mat=unpackRay(atVertex(integerOp(128,src,44)));
    let attrib=atVertex(integerOp(128,src,45));
    save4(probePtr(dest),vector(raw.x,raw.y,raw.z,component(attrib,2)));
    save4(probePtr(integerOp(128,dest,44)),vector(mat.x,mat.y,mat.z,component(attrib,3)));
    op(2,249);word(done);op(2,248);word(done);op(1,253);op(1,56);
    return finishModule(body);
}
fn initHitCache(){
    if !cacheHits{return;}
    let out=record(0);let layout=record(30);
    put(layout+20,1);linkAt(layout+24,layout+80);wide(layout+80,rayLayout);
    put(layout+32,1);linkAt(layout+40,layout+48);put(layout+48,32);put(layout+56,16);
    check(vkCreatePipelineLayout(device,addr(layout),0,addr(out)));hitLayout=read64(out);
    let module=buildRecordShader(false);let cp=record(29);put(cp+24,18);put(cp+44,32);
    wide(cp+48,module);wide(cp+56,cs("main\0"));wide(cp+72,hitLayout);
    check(vkCreateComputePipelines(device,0,1,addr(cp),0,addr(out)));hitPipe=read64(out);
    vkDestroyShaderModule(device,module,0);
    hitSync=record(46);put(hitSync+16,64);put(hitSync+20,32);hitParams=record(0);
    puts(cs("Compact hit records 32 bytes\0"));
}
fn cacheTriangles(first:i64,count:i64,base:i64){
    if count==0{return;}
    floatAt(hitParams,(first/3) as f64);floatAt(hitParams+4,(count/3) as f64);
    let target=hitTriangle(first,base);
    if target<0 || (target+count/3)*32>hitBytes{finish(181);}
    floatAt(hitParams+8,target as f64);
    vkCmdPushConstants(commands,hitLayout,32,0,16,addr(hitParams));
    vkCmdDispatch(commands,((count/3)+63)/64,1,1);
}
fn updateHitCache(){
    if !cacheHits{return;}
    vkCmdBindPipeline(commands,1,hitPipe);
    vkCmdBindDescriptorSets(commands,1,hitLayout,0,1,addr(raySet),0,0);
    if firstBuild{cacheTriangles(3,staticCount-3,0);}
    let first=staticCount+dynamicBase;
    if !firstBuild && hitSkipEnd-hitSkipStart>=12000{
        cacheTriangles(first,hitSkipStart-first,dynamicBase);
        cacheTriangles(hitSkipEnd,movingEnd+dynamicBase-hitSkipEnd,dynamicBase);
        reusedHits+=(hitSkipEnd-hitSkipStart)/3;
    }else{cacheTriangles(first,movingEnd-staticCount,dynamicBase);}
    if compactHits && reuseSkin{rememberHitLayout();}
    vkCmdPipelineBarrier(commands,2048,128,0,1,addr(hitSync),0,0,0,0);
}
fn releaseHitCache(){
    if !cacheHits{return;}
    vkDestroyPipeline(device,hitPipe,0);vkDestroyPipelineLayout(device,hitLayout,0);
    vkDestroyBuffer(device,read64(hitBuffer),0);
}
