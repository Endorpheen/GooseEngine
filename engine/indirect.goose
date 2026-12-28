// Fixed pages of complete triangles. One compute invocation owns each command.
extern fn vkCreateComputePipelines(a:i64,b:i64,c:i64,d:i64,e:i64,f:i64)->i32;
extern fn vkCmdDispatch(a:i64,b:i64,c:i64,d:i64);
extern fn vkCmdDrawIndirect(a:i64,b:i64,c:i64,d:i64,e:i64);
extern fn vkGetPhysicalDeviceFeatures(a:i64,b:i64);
var indirect:bool=false;
var staticPlain:bool=false;
// Signed end offsets preserve draw order. Only mixed packets need the
// full material pipeline. Overflow falls back to one full-scene draw.
// Only for packets already certified plain. Each triangle has a uniform
// tag and nonnegative grain cannot interpolate into a bark or film band.
var rigidRun:bool[128];
fn rigidSurface(stream:const f32[:],count:i64)->bool{
    var i:i64=0;while i<count{
        let tag=stream[i*12+11] as f64;
        if !(stream[i*12+10]>=0.0) || absf(tag-0.245)<0.008 || !(tag> -2.49 && tag<0.5){return false;}
        i+=1;
    }
    return true;
}
var materialRuns:i64[128];var materialCount:i64=0;
fn recordMaterialRun(stop:i64,plain:bool,rigid:bool){
    if materialCount<0{return;}
    var end=stop;if !plain{end= -stop;}
    if materialCount>0 && (materialRuns[..][materialCount-1]>0)==plain && rigidRun[..][materialCount-1]==rigid{
        materialRuns[materialCount-1]=end;return;
    }
    if materialCount==128{materialCount= -1;return;}
    rigidRun[materialCount]=rigid;
    materialRuns[materialCount]=end;materialCount+=1;
}
fn drawStaticMaterials(){
    if !indirect || plainPipe==0 || materialCount<=0{staticDraw();return;}
    var i:i64=0;var start:i64=0;var plain=false;
    while i<materialCount{
        let end=materialRuns[..][i];var stop=end;
        plain=end>0;
        if plain{
            var selected=plainPipe;if rigidPipe!=0 && rigidRun[..][i]{selected=rigidPipe;}
            vkCmdBindPipeline(commands,0,selected);
        }
        else{stop= -end;vkCmdBindPipeline(commands,0,hdrPipeline);}
        vkCmdDrawIndirect(commands,read64(commandsBuffer),16*start,stop-start,16);
        start=stop;i+=1;
    }
    if plain{vkCmdBindPipeline(commands,0,hdrPipeline);}
}
var packetCount:i64=0;
var commandsBuffer:i64=0;
var commandMap:i64=0;
var packets:i64=0;
var cullLayout:i64=0;
var cullPipeline:i64=0;
var cullSet:i64=0;
var cullSetLayout:i64=0;
var cullPool:i64=0;
var cullBarrier:i64=0;
fn enableIndirect(dc:i64,physical:i64,compute:bool){
    let features=record(0);vkGetPhysicalDeviceFeatures(physical,addr(features));
    indirect=option("GOOSE_INDIRECT\0",1)!=0 && get(features+36)!=0 && compute;
    if indirect {let used=record(0);put(used+36,1);linkAt(dc+64,used);}
}
fn boundPacket(first:i64,n:i64,info:i64){
    let ptr=unsafe_c_bits(unsafe_c_address<c_ptr<f32>>(data[0])) as i64;
    memcpy(ptr,vertexMap+48*first,n*48);
    let stream=data[..];
    if wallTest{scanLampWalls(stream,n);}
    if plainPipe!=0{
        let plain=plainSurface(stream,n,0,0.0) && (!paneOptics || !transmittingMesh(stream,n));
        recordMaterialRun((first-3)/192+1,plain,plain && rigidPipe!=0 && rigidSurface(stream,n));
        if !plain{staticPlain=false;}
    }
    var lo:f64[3];var hi:f64[3];var i:i64=0;
    while i<3 {lo[i]=100000.0;hi[i]= -100000.0;i+=1;}
    i=0;
    while i<n{
        var k:i64=0;
        while k<3{
            let value=stream[i*12+k] as f64;
            if value<lo[k]{lo[k]=value;}if value>hi[k]{hi[k]=value;}k+=1;
        }
        i+=1;
    }
    if solarCull && first<casterEnd{includeCasterPacket(first,lo[..],hi[..]);}
    var r:f64=0.0;i=0;
    while i<3{
        floatAt(info+4*i,(lo[i]+hi[i])*0.5);
        let half=(hi[i]-lo[i])*0.5;r+=half*half;i+=1;
    }
    floatAt(info+12,sqrt(r)+0.01);
}
fn packetShader()->i64{
    serial=64;words=0;literalCount=0;
    word(0x07230203);word(66304);word(0);word(5120);word(0);
    op(2,17);word(1);
    op(6,11);word(9);word(0x4c534c47);word(0x6474732e);word(0x3035342e);word(0);
    op(3,14);word(0);word(1);
    op(6,15);word(5);word(10);word(0x6e69616d);word(0);word(14);
    op(6,16);word(10);word(17);word(64);word(1);word(1);
    op(4,71);word(14);word(11);word(28);
    op(3,71);word(38);word(2);
    var i:i64=0;
    while i<4{op(5,72);word(38);word(i);word(35);word(16*i);i+=1;}
    i=0;
    while i<2{
        let id=20+i*6;
        op(4,71);word(id);word(6);word(16);op(3,71);word(id+1);word(2);
        op(5,72);word(id+1);word(0);word(35);word(0);
        op(4,71);word(id+3);word(34);word(0);op(4,71);word(id+3);word(33);word(i);i+=1;
    }
    op(2,19);word(1);op(3,33);word(2);word(1);
    op(3,22);word(3);word(32);op(4,23);word(4);word(3);word(4);
    op(2,20);word(17);op(4,21);word(42);word(32);word(0);
    op(4,23);word(11);word(42);word(3);op(4,23);word(12);word(42);word(4);
    op(4,32);word(13);word(1);word(11);op(4,59);word(13);word(14);word(1);
    op(6,30);word(38);word(4);word(4);word(4);word(4);
    op(4,32);word(39);word(9);word(38);op(4,32);word(40);word(9);word(4);
    op(4,59);word(39);word(41);word(9);
    i=0;while i<4{op(4,43);word(42);word(43+i);word(i);i+=1;}
    i=0;
    while i<2{
        let id=20+i*6;
        op(3,29);word(id);if i==0{word(4);}else{word(12);}
        op(3,30);word(id+1);word(id);op(4,32);word(id+2);word(12);word(id+1);
        op(4,59);word(id+2);word(id+3);word(12);i+=1;
    }
    op(4,32);word(33);word(12);word(4);op(4,32);word(34);word(12);word(42);
    let body=words;words+=4096;
    op(5,54);word(1);word(10);word(0);word(2);op(2,248);word(35);
    op(4,61);word(11);word(36);word(14);
    op(5,81);word(42);word(37);word(36);word(0);
    op(6,65);word(33);word(50);word(23);word(43);word(37);load4(51,50);
    let center=vector(component(51,0),component(51,1),component(51,2),lit(1.0));
    let radius=component(51,3);
    var coord:i64[4];i=0;
    while i<4{
        let row=pushRow(i);let id=fresh();op(5,148);word(3);word(id);word(row);word(center);
        coord[i]=id;i+=1;
    }
    let ratio=1.48*(height as f64)/(width as f64);
    let xMargin=subf(plus(coord[3],scale(radius,sqrt(1.0+ratio*ratio))),ext(4,coord[0]));
    let yMargin=subf(plus(coord[3],scale(radius,sqrt(1.0+1.48*1.48))),ext(4,coord[1]));
    let visible=above(ext2(37,plus(coord[2],radius),ext2(37,xMargin,yMargin)),0.0);
    op(6,169);word(42);word(52);word(visible);word(44);word(43);
    op(7,65);word(34);word(53);word(29);word(43);word(37);word(44);
    save4(53,52);op(1,253);op(1,56);
    return finishModule(body);
}
fn prepareIndirect(){
    wallCount=0;wallFrames=0;wallSplit=0;
    wallSearches=0;wallCandidates=0;
    casterGroups=0;culledCasters=0;solarCull=option("GOOSE_SOLAR_CULL\0",1)!=0;
    materialCount=0;
    staticPlain=indirect && plainPipe!=0;
    if !indirect{return;}
    packetCount=(staticCount-3+191)/192;
    let size=((packetCount+63)/64)*1024;
    commandsBuffer=buffer(size,288);commandMap=bindResource(read64(commandsBuffer),false);
    packets=buffer(size,32);let p=bindResource(read64(packets),false);
    memset(commandMap,0,size);memset(p,0,size);
    let entry=record(0);var i:i64=0;
    while i<packetCount{
        let first=3+i*192;
        var count=staticCount-first;if count>192{count=192;}
        boundPacket(first,count,entry);
        memcpy(p+i*16,addr(entry),16);
        put(entry,count);put(entry+4,1);put(entry+8,first);put(entry+12,0);
        memcpy(commandMap+i*16,addr(entry),16);i+=1;
    }
    if wallTest && indexedWalls{indexWalls();}
    let out=record(0);let sl=record(32);put(sl+20,2);linkAt(sl+24,sl+32);
    i=0;while i<2{let b=sl+32+i*24;put(b,i);put(b+4,7);put(b+8,1);put(b+12,32);i+=1;}
    check(vkCreateDescriptorSetLayout(device,addr(sl),0,addr(out)));cullSetLayout=read64(out);
    let dp=record(33);put(dp+20,1);put(dp+24,1);linkAt(dp+32,dp+40);put(dp+40,7);put(dp+44,2);
    check(vkCreateDescriptorPool(device,addr(dp),0,addr(out)));cullPool=read64(out);
    let ds=record(34);wide(ds+16,cullPool);put(ds+24,1);linkAt(ds+32,ds+40);wide(ds+40,cullSetLayout);
    cullSet=record(0);check(vkAllocateDescriptorSets(device,addr(ds),addr(cullSet)));
    i=0;while i<2{
        let wr=record(35);wide(wr+16,read64(cullSet));put(wr+24,i);put(wr+32,1);put(wr+36,7);
        linkAt(wr+48,wr+64);wide(wr+64,read64(packets));if i==1{wide(wr+64,read64(commandsBuffer));}
        wide(wr+80,size);vkUpdateDescriptorSets(device,1,addr(wr),0,0);i+=1;
    }
    let layout=record(30);put(layout+20,1);linkAt(layout+24,ds+40);
    put(layout+32,1);linkAt(layout+40,layout+48);put(layout+48,32);put(layout+56,64);
    check(vkCreatePipelineLayout(device,addr(layout),0,addr(out)));cullLayout=read64(out);
    let module=packetShader();let cp=record(29);put(cp+24,18);put(cp+44,32);
    wide(cp+48,module);wide(cp+56,cs("main\0"));wide(cp+72,cullLayout);
    check(vkCreateComputePipelines(device,0,1,addr(cp),0,addr(out)));cullPipeline=read64(out);
    vkDestroyShaderModule(device,module,0);
    cullBarrier=record(46);put(cullBarrier+16,64);put(cullBarrier+20,1);
    logNum("GPU draw packets %ld\n\0",packetCount);
    logNum("Static material runs %ld\n\0",materialCount);
    var covered:i64=0;var prior:i64=0;i=0;while i<materialCount{
        var stop=materialRuns[..][i];if stop<0{stop= -stop;}
        if rigidRun[..][i]{covered+=stop-prior;}prior=stop;i+=1;
    }
    logNum("Rigid static packets %ld\n\0",covered);
    if staticPlain{puts(cs("Coat-free static pipeline\0"));}
}
fn cullScene(){
    if !indirect{return;}
    vkCmdBindPipeline(commands,1,cullPipeline);
    vkCmdBindDescriptorSets(commands,1,cullLayout,0,1,addr(cullSet),0,0);
    vkCmdPushConstants(commands,cullLayout,32,0,64,addr(matrix));
    vkCmdDispatch(commands,(packetCount+63)/64,1,1);
    vkCmdPipelineBarrier(commands,2048,2,0,1,addr(cullBarrier),0,0,0,0);
}
fn staticDraw(){
    if indirect{vkCmdDrawIndirect(commands,read64(commandsBuffer),0,packetCount,16);}
    else{vkCmdDraw(commands,staticCount-3,1,3,0);}
}
fn closeIndirect(){
    if !indirect{return;}
    vkDestroyPipeline(device,cullPipeline,0);vkDestroyPipelineLayout(device,cullLayout,0);
    vkDestroyDescriptorPool(device,cullPool,0);vkDestroyDescriptorSetLayout(device,cullSetLayout,0);
    vkDestroyBuffer(device,read64(packets),0);vkDestroyBuffer(device,read64(commandsBuffer),0);
}
fn packetStats(){
    if !indirect{return;}
    let readback=record(0);var i:i64=0;var shown:i64=0;
    while i<packetCount{
        memcpy(addr(readback),commandMap+i*16,16);
        if get(readback+4)>0{shown+=1;}i+=1;
    }
    logNum("Visible packets %ld\n\0",shown);
}

// Group eight adjacent 192-vertex packets. The groups are independent
// of the camera frustum because off-screen geometry can still cast shadows.
const casterGroup:i64=1536;
var casterBounds:f32[1920];var casterGroups:i64=0;
var solarCull:bool=true;var culledCasters:i64=0;
fn includeCasterPacket(first:i64,lo:const f64[:],hi:const f64[:]){
    let index=(first-3)/casterGroup;
    if index>=320{return;}
    let p=index*6;var k:i64=0;
    while k<3{
        if index>=casterGroups || lo[k]<(casterBounds[..][p+k] as f64){casterBounds[p+k]=lo[k] as f32;}
        if index>=casterGroups || hi[k]>(casterBounds[..][p+k+3] as f64){casterBounds[p+k+3]=hi[k] as f32;}
        k+=1;
    }
    casterGroups=index+1;
}
fn casterBox(i:i64)->PoseBox{
    let p=i*6;let v=casterBounds[..];
    let a=joint(v[p] as f64,v[p+1] as f64,v[p+2] as f64);
    let b=joint(v[p+3] as f64,v[p+4] as f64,v[p+5] as f64);
    let half=vectorTo(a,b);
    return PoseBox{center:offsetJoint(a,half,0.5),extent:joint(0.5*half.x+0.01,0.5*half.y+0.01,0.5*half.z+0.01)};
}
fn solarStatic(){
    if !solarCull || !indirect || casterEnd-3>casterGroups*casterGroup{
        vkCmdDraw(commands,casterEnd-3,1,3,0);return;
    }
    var start:i64=3;var at:i64=3;var i:i64=0;
    while at<casterEnd{
        var stop=at+casterGroup;if stop>casterEnd{stop=casterEnd;}
        if outsideView(casterBox(i),true){
            if at>start{vkCmdDraw(commands,at-start,1,start,0);}
            culledCasters+=stop-at;start=stop;
        }
        at=stop;i+=1;
    }
    if at>start{vkCmdDraw(commands,at-start,1,start,0);}
}
