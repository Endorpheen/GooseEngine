extern fn vkCreateInstance(a:i64,b:i64,c:i64)->i32;
extern fn vkEnumeratePhysicalDevices(a:i64,b:i64,c:i64)->i32;
extern fn vkGetPhysicalDeviceProperties(a:i64,b:i64);
extern fn vkGetPhysicalDeviceMemoryProperties(a:i64,b:i64);
extern fn vkGetPhysicalDeviceQueueFamilyProperties(a:i64,b:i64,c:i64);
extern fn vkCreateDevice(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkGetDeviceQueue(a:i64,b:i64,c:i64,d:i64);
extern fn vkCreateBuffer(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkCreateImage(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkGetBufferMemoryRequirements(a:i64,b:i64,c:i64);
extern fn vkGetImageMemoryRequirements(a:i64,b:i64,c:i64);
extern fn vkAllocateMemory(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkBindBufferMemory(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkBindImageMemory(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkMapMemory(a:i64,b:i64,c:i64,d:i64,e:i64,f:i64)->i32;
extern fn vkCreateImageView(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkCreateRenderPass(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkCreateFramebuffer(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkCreateShaderModule(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkCreatePipelineLayout(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkCreateGraphicsPipelines(a:i64,b:i64,c:i64,d:i64,e:i64,f:i64)->i32;
extern fn vkCreateCommandPool(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkAllocateCommandBuffers(a:i64,b:i64,c:i64)->i32;
extern fn vkBeginCommandBuffer(a:i64,b:i64)->i32;
extern fn vkCmdBeginRenderPass(a:i64,b:i64,c:i64);
extern fn vkCmdNextSubpass(a:i64,b:i32);
extern fn vkCmdBindPipeline(a:i64,b:i64,c:i64);
extern fn vkCmdBindVertexBuffers(a:i64,b:i64,c:i64,d:i64,e:i64);
extern fn vkCmdDraw(a:i64,b:i64,c:i64,d:i64,e:i64);
extern fn vkCmdEndRenderPass(a:i64);
extern fn vkCmdCopyImageToBuffer(a:i64,b:i64,c:i64,d:i64,e:i64,f:i64);
extern fn vkEndCommandBuffer(a:i64)->i32;
extern fn vkQueueSubmit(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkQueueWaitIdle(a:i64)->i32;
extern fn vkDestroyDevice(a:i64,b:i64);
extern fn vkDestroyInstance(a:i64,b:i64);
var width:i64=1280;
var height:i64=720;
var adapter:i64=0;
var device:i64=0;
var instance:i64=0;
var queue:i64=0;
var memoryTypes:i64=0;
var renderPass:i64=0;
var framebuffer:i64=0;
var pipeline:i64=0;
var commands:i64=0;
var submit:i64=0;
var beginInfo:i64=0;
var passInfo:i64=0;
var region:i64=0;
var colorImage:i64=0;
var vertices:i64=0;
var pixels:i64=0;
var vertexMap:i64=0;
var pixelMap:i64=0;
var allocations:i64=0;
fn check(result:i32){
    if result!=0 {logNum("Vulkan error %ld\n\0",result as i64);finish(2);}
}
fn gpu()->i64 {
    let ci=record(1);
    let app=record(0);put(app+44,4202496);linkAt(ci+24,app);
    instanceExtensions(ci);
    let out=record(0);
    check(vkCreateInstance(addr(ci),0,addr(out)));
    instance=read64(out);
    let count=record(16);
    let list=record(0);
    let props=record(0);cursor+=4096;
    check(vkEnumeratePhysicalDevices(instance,addr(count),addr(list)));
    if get(count)==0 {finish(3);}
    var physical=read64(list);
    var i:i64=0;
    while i<get(count){
        vkGetPhysicalDeviceProperties(read64(list+i*8),addr(props));
        if get(props+16)==2 {physical=read64(list+i*8);break;}
        i+=1;
    }
    vkGetPhysicalDeviceProperties(physical,addr(props));
    puts(addr(props+20));
    let deviceVersion=get(props);
    memoryTypes=record(0);cursor+=1024;
    vkGetPhysicalDeviceMemoryProperties(physical,addr(memoryTypes));
    put(count,64);
    vkGetPhysicalDeviceQueueFamilyProperties(physical,addr(count),addr(props));
    var family:i64=0;
    while family<get(count) && (get(props+family*24)&1)==0 {family+=1;}
    if family==get(count){finish(4);}
    let q=record(2);
    put(q+20,family);put(q+24,1);linkAt(q+32,q+96);put(q+96,0x3f800000);
    let dc=record(3);
    skinSupported=(get(props+family*24)&2)!=0 && option("GOOSE_SKIN\0",1)!=0;
    enableIndirect(dc,physical,(get(props+family*24)&2)!=0);
    put(dc+20,1);linkAt(dc+24,q);
    deviceExtensions(dc,physical,family);adapter=physical;
    enableShared(dc,physical);
    enableTransfer(dc,q,props,get(count),family);
    rayFeatures(dc,physical,deviceVersion);
    check(vkCreateDevice(physical,addr(dc),0,addr(out)));
    device=read64(out);
    vkGetDeviceQueue(device,family,0,addr(out));queue=read64(out);
    return family;
}
fn bindResource(handle:i64,image:bool)->i64{return bindStorage(handle,image,false);}
fn bindStorage(handle:i64,image:bool,localOnly:bool)->i64 {
    let req=record(0);
    var flags:i64=6;if localOnly{flags=1;}
    let readback=!image && pixels!=0 && handle==read64(pixels);
    if image {vkGetImageMemoryRequirements(device,handle,addr(req));flags=1;}
    else {vkGetBufferMemoryRequirements(device,handle,addr(req));}
    var i:i64=0;
    while i<get(memoryTypes) {
        if (get(req+16)&(1<<i))!=0 && (get(memoryTypes+4+i*8)&flags)==flags {break;}
        i+=1;
    }
    if i==get(memoryTypes){finish(5);}
    if readback {
        var k:i64=0;
        while k<get(memoryTypes){
            if (get(req+16)&(1<<k))!=0 && (get(memoryTypes+4+k*8)&14)==14 {i=k;break;}
            k+=1;
        }
        logNum("Readback memory flags %ld\n\0",get(memoryTypes+4+i*8));
    }
    let ai=record(5);
    wide(ai+16,read64(req));put(ai+24,i);
    let out=record(0);
    check(vkAllocateMemory(device,addr(ai),0,addr(out)));
    let m=read64(out);
    wide(allocations+8*get(allocations)+8,m);put(allocations,get(allocations)+1);
    if image {check(vkBindImageMemory(device,handle,m,0));return 0;}
    check(vkBindBufferMemory(device,handle,m,0));
    if localOnly{return 0;}
    check(vkMapMemory(device,m,0,read64(req),0,addr(out)));
    return read64(out);
}
fn buffer(size:i64,usage:i64)->i64 {
    let bi=record(12);
    wide(bi+24,size);put(bi+32,usage);
    let out=record(0);
    check(vkCreateBuffer(device,addr(bi),0,addr(out)));
    return out;
}
fn target(format:i64,usage:i64,aspect:i64)->i64 {
    let im=record(14);
    if dma && format==44{put(im+60,1);put(im+64,2);linkAt(im+72,familyIndices);}
    put(im+20,1);put(im+24,format);put(im+28,width);put(im+32,height);
    put(im+36,1);put(im+40,1);put(im+44,1);put(im+48,1);put(im+56,usage);
    if format==97 && usage==23{put(im+40,levels);}
    let out=record(0);
    check(vkCreateImage(device,addr(im),0,addr(out)));
    let h=read64(out);
    if aspect==1 {colorImage=h;}
    bindResource(h,true);
    let vi=record(15);
    wide(vi+24,h);put(vi+32,1);put(vi+36,format);
    put(vi+56,aspect);put(vi+64,1);put(vi+72,1);
    check(vkCreateImageView(device,addr(vi),0,addr(out)));
    wide(out+8,h);
    return out;
}
var views:i64=0;
var colorTarget:i64=0;
var depthTarget:i64=0;
fn targets(){
    var format:i64=97;var use:i64=23;var finalState:i64=6;
    if post {format=44;use=17;finalState=6;}
    colorTarget=target(format,use,1);depthTarget=0;if !post{depthTarget=target(126,32|128,2);}
    views=record(0);wide(views,read64(colorTarget));if !post{wide(views+8,read64(depthTarget));}
    let a=record(0);
    put(a+4,format);put(a+8,1);put(a+12,1);put(a+20,2);put(a+24,1);put(a+32,finalState);
    put(a+40,126);put(a+44,1);put(a+48,1);put(a+52,1);put(a+56,2);put(a+60,1);put(a+68,3);
    let refs=record(0);put(refs+4,2);put(refs+8,1);put(refs+12,3);
    let sub=record(0);put(sub+24,1);linkAt(sub+32,refs);linkAt(sub+48,refs+8);
    let dep=record(0);put(dep+4,4294967295);put(dep+8,1024);put(dep+12,4096);
    put(dep+16,256);put(dep+20,2048);
    let rp=record(38);
    put(rp+20,2);linkAt(rp+24,a);put(rp+32,1);linkAt(rp+40,sub);put(rp+48,1);linkAt(rp+56,dep);
    let out=record(0);
    if !post && rayMode>=2{
        indirectImage=target(97,20,1);wide(views+16,read64(indirectImage));
        copyRecord(a+72,a,36);put(a+104,5);put(rp+20,3);
        linkAt(sub+48,refs+16);put(refs+16,1);put(refs+20,3);put(refs+8,2);put(refs+12,2);put(sub+24,2);
        put(dep+12,4224);put(dep+20,2080);
    }
    if post{put(rp+20,1);wide(sub+48,0);}else{
        // The volume subpass tests and reads the same D32 attachment.
        put(a+68,4);put(refs+24,1);put(refs+28,4);
        let volumes=sub+72;copyRecord(volumes,sub,72);
        put(volumes+8,1);linkAt(volumes+16,refs+24);linkAt(volumes+48,refs+24);
        if heatOptics{
            // Only the volume subpass writes the R16F column integral.
            let slot=get(rp+20);let colors=get(sub+24);
            heatImage=target(76,20,1);wide(views+8*slot,read64(heatImage));
            let desc=a+slot*36;copyRecord(desc,a,36);put(desc+4,76);put(desc+32,5);
            put(rp+20,slot+1);put(volumes+24,colors+1);
            let output=refs+32;copyRecord(output,refs,colors*8);linkAt(volumes+32,output);
            put(output+8*colors,slot);put(output+8*colors+4,2);
            put(dep+12,4224);put(dep+20,2080);
        }
        put(rp+32,2);put(rp+48,2);put(dep,1);
        let between=dep+28;put(between+4,1);
        put(between+8,256|512|1024);put(between+12,128|256|512|1024);
        put(between+16,256|1024);put(between+20,16|128|256|512);put(between+24,1);
    }
    check(vkCreateRenderPass(device,addr(rp),0,addr(out)));renderPass=read64(out);
    let fb=record(37);wide(fb+24,renderPass);put(fb+32,2);linkAt(fb+40,views);
    put(fb+48,width);put(fb+52,height);put(fb+56,1);put(fb+32,get(rp+20));
    check(vkCreateFramebuffer(device,addr(fb),0,addr(out)));framebuffer=read64(out);
}
fn floatAt(o:i64,v:f64){
    var f=v as f32;
    memcpy(addr(o),unsafe_c_bits(unsafe_c_address<c_ptr<f32>>(f)) as i64,4);
}
var layoutHandle:i64=0;
fn graphics(){
    let out=record(0);
    let layout=record(30);put(layout+32,1);linkAt(layout+40,layout+48);put(layout+48,17);put(layout+56,128);
    if post{put(layout+20,1);linkAt(layout+24,layout+80);wide(layout+80,setLayout);}
    if !post && !makingDepth && shadowed(){put(layout+20,1);linkAt(layout+24,layout+80);wide(layout+80,lightSetLayout);}
    if !post && !makingDepth && !firePass && rayMode!=0{put(layout+20,1+traceSetIndex());linkAt(layout+24,layout+80);wide(layout+80+8*traceSetIndex(),rayLayout);}
    if firePass{put(layout+20,1+depthSetIndex());linkAt(layout+24,layout+80);wide(layout+80+8*depthSetIndex(),volumeSetLayout);}
    check(vkCreatePipelineLayout(device,addr(layout),0,addr(out)));
    layoutHandle=read64(out);
    let st=record(18);
    let vs=shader(true);
    var fs:i64=0;if !makingDepth && !depthOnly{fs=shader(false);}
    put(st+20,1);wide(st+24,vs);wide(st+32,cs("main\0"));
    put(st+48,18);put(st+68,16);wide(st+72,fs);wide(st+80,cs("main\0"));
    let binding=record(0);put(binding+4,48);
    let attributes=record(0);
    var i:i64=0;
    while i<3 {
        put(attributes+i*16,i);put(attributes+i*16+8,109);put(attributes+i*16+12,i*16);i+=1;
    }
    let vi=record(19);put(vi+20,1);linkAt(vi+24,binding);put(vi+32,3);linkAt(vi+40,attributes);
    // World-space casters only need XYZ. The missing W defaults to one.
    if makingDepth && positionShadows{put(vi+32,1);put(attributes+8,106);}
    let ia=record(20);put(ia+20,3);
    let vp=record(0);floatAt(vp+8,width as f64);floatAt(vp+12,height as f64);floatAt(vp+20,1.0);
    put(vp+32,width);put(vp+36,height);
    let viewport=record(22);put(viewport+20,1);linkAt(viewport+24,vp);put(viewport+32,1);linkAt(viewport+40,vp+24);
    let raster=record(23);floatAt(raster+56,1.0);
    let multi=record(24);put(multi+20,1);
    let depth=record(25);put(depth+20,1);put(depth+24,1);put(depth+28,3);
    let ba=record(0);put(ba+28,15);
    let blend=record(26);put(blend+28,1);linkAt(blend+32,ba);
    let gp=record(28);
    put(gp+20,2);linkAt(gp+24,st);linkAt(gp+32,vi);linkAt(gp+40,ia);
    linkAt(gp+56,viewport);linkAt(gp+64,raster);linkAt(gp+72,multi);linkAt(gp+80,depth);
    linkAt(gp+88,blend);wide(gp+104,layoutHandle);wide(gp+112,renderPass);
    if firePass{put(gp+120,1);}
    if firePass || (runoffPass && !fullRunoff){
        put(depth+24,0);put(ba,1);put(ba+4,1);put(ba+8,7);put(ba+20,1);
        copyRecord(ba+32,ba,32);
    }
    if !post && !makingDepth && rayMode>=2 {put(blend+28,2);put(ba+60,15);}
    if firePass && heatOptics{
        let colors=get(blend+28);
        copyRecord(ba+32*colors,ba,32);put(blend+28,colors+1);
    }
    if post{wide(gp+80,0);}
    // Equal depth is sufficient only when every opaque draw was prefilled.
    if pageDepth==2 && !depthOnly && !post && !makingDepth && !liquidPass && !firePass{
        put(depth+24,0);put(depth+28,2);
    }
    if depthOnly{put(gp+20,1);put(ba+28,0);put(ba+60,0);}
    if makingDepth{
        let dynamicState=record(27);put(dynamicState+20,2);linkAt(dynamicState+24,dynamicState+32);put(dynamicState+36,1);linkAt(gp+96,dynamicState);
    }
    if makingDepth{put(gp+20,1);put(blend+28,0);wide(blend+32,0);}
    check(vkCreateGraphicsPipelines(device,0,1,addr(gp),0,addr(out)));
    pipeline=read64(out);
    vkDestroyShaderModule(device,vs,0);vkDestroyShaderModule(device,fs,0);
}
var pool:i64=0;
var graphicsFamily:i64=0;
fn initRenderer(){
    queryPool=0;codeBase=0;
    graphicsFamily=gpu();
    let deviceProps=record(0);cursor+=4096;vkGetPhysicalDeviceProperties(adapter,addr(deviceProps));initStamps(deviceProps);
    sizeScene(get(deviceProps+324));
    allocations=record(0);record(0);
    mappedScene=mapSceneBuffer();
    var readbackUsage:i64=0;if auditGround || auditArmor{readbackUsage=2;}
    if !mappedScene{
        if rayMode!=0{vertices=rtBuffer(sceneBytes,524449|readbackUsage,true);vertexMap=read64(vertices+16);}
        else{vertices=buffer(sceneBytes,128|32|1|readbackUsage);vertexMap=bindResource(read64(vertices),false);}
    }
    pixels=0;pixelMap=0;
    countV=0;buffered=0;total=0;openPages();
}
fn prepareScene(){
    let family=graphicsFamily;prepareVapor();accelerationInit();
    preparePages();
    preparePost();
    prepareIndirect();
    initProbes();
    initHitCache();
    prepareSkin();
    let cp=record(39);put(cp+16,2);put(cp+20,family);
    let out=record(0);
    check(vkCreateCommandPool(device,addr(cp),0,addr(out)));pool=read64(out);
    let cb=record(40);wide(cb+16,pool);put(cb+28,1);
    check(vkAllocateCommandBuffers(device,addr(cb),addr(out)));commands=read64(out);
    beginInfo=record(42);
    passInfo=record(43);wide(passInfo+16,renderPass);wide(passInfo+24,framebuffer);
    put(passInfo+40,width);put(passInfo+44,height);put(passInfo+48,2);
    let clear=record(0);put(clear+16,0x3f800000);linkAt(passInfo+56,clear);
    hdrInfo=record(0);copyRecord(hdrInfo,passInfo,64);wide(hdrInfo+16,hdrPass);wide(hdrInfo+24,hdrFrame);
    if rayMode>=2{put(hdrInfo+48,3);}
    if heatOptics{put(hdrInfo+48,get(hdrInfo+48)+1);}
    region=record(0);put(region+16,1);put(region+28,1);
    put(region+44,width);put(region+48,height);put(region+52,1);
    submit=record(4);put(submit+40,1);linkAt(submit+48,out);
    swapInit(adapter);
    if !direct{outputBuffer();}
    if !overlap{dma=false;}
    setupTransfer();
    put(passInfo+48,1);
}
var data:f32[49152];
var countV:i64=0;
fn draw(){
    prepareCameraMask();
    awaitDraw();
    waitStart();if !acquire(){return;}waitEnd(8);
    if overlap {
        previousReady=inFlight;
        if inFlight{waitStart();check(vkQueueWaitIdle(queue));waitEnd(7);readStamps();}
        if countV-staticCount>slotVertices{finish(11);}
        wide(region,slot*pixelStride);
    }
    flushMesh();
    check(vkBeginCommandBuffer(commands,addr(beginInfo)));
    if queryPool!=0{vkCmdResetQueryPool(commands,queryPool,0,stampCount);vkCmdWriteTimestamp(commands,1,queryPool,0);}
    uploadVapor();
    rebuildAcceleration();
    stageMark(1);
    updateProbes();
    cullScene();
    stageMark(2);
    renderShadow();
    stageMark(3);
    renderWorld();
    stageMark(4);
    makePyramid();
    stageMark(5);
    chooseOutput();
    vkCmdBeginRenderPass(commands,addr(passInfo),0);
    vkCmdBindPipeline(commands,0,pipeline);
    vkCmdPushConstants(commands,layoutHandle,17,0,128,addr(matrix));
    vkCmdBindDescriptorSets(commands,0,layoutHandle,0,1,addr(desc),0,0);
    bindSceneVertices();
    vkCmdDraw(commands,3,1,0,0);
    vkCmdEndRenderPass(commands);
    stageMark(6);
    if auditGround || auditArmor{groundReadback();}
    if direct {swapCopy();}else if !dma{vkCmdCopyImageToBuffer(commands,colorImage,6,read64(pixels),1,addr(region));}
    if queryPool!=0{vkCmdWriteTimestamp(commands,8192,queryPool,7);}
    check(vkEndCommandBuffer(commands));
    if overlap && displaying==slot{waitStart();finishDisplay();waitEnd(8);}
    var fence:i64=0;if direct{fence=read64(renderFence);}
    check(vkQueueSubmit(queue,1,addr(submit),fence));
    if dma{sendCopy();}
    if direct{pendingDraw=true;swapPresent();slot=1-slot;dynamicBase=slot*slotVertices;return;}
    if overlap{inFlight=true;slot=1-slot;dynamicBase=slot*slotVertices;return;}
    waitStart();check(vkQueueWaitIdle(queue));waitEnd(7);readStamps();
}
extern fn vkDestroyShaderModule(d:i64,h:i64,a:i64);
extern fn vkDestroyCommandPool(d:i64,h:i64,a:i64);
extern fn vkDestroyPipeline(d:i64,h:i64,a:i64);
extern fn vkDestroyPipelineLayout(d:i64,h:i64,a:i64);
extern fn vkDestroyFramebuffer(d:i64,h:i64,a:i64);
extern fn vkDestroyRenderPass(d:i64,h:i64,a:i64);
extern fn vkDestroyImageView(d:i64,h:i64,a:i64);
extern fn vkDestroyImage(d:i64,h:i64,a:i64);
extern fn vkDestroyBuffer(d:i64,h:i64,a:i64);
extern fn vkFreeMemory(d:i64,h:i64,a:i64);
fn shutdownRenderer(){
    closeTransfer();
    if queryPool!=0{vkDestroyQueryPool(device,queryPool,0);queryPool=0;}
    swapClose();
    vkDestroyCommandPool(device,pool,0);
    vkDestroyPipeline(device,pipeline,0);vkDestroyPipelineLayout(device,layoutHandle,0);
    releasePost();
    closeIndirect();
    closeProbes();
    closeSkin();
    releaseHitCache();
    closePages();
    releaseAcceleration();
    vkDestroyFramebuffer(device,framebuffer,0);vkDestroyRenderPass(device,renderPass,0);
    vkDestroyImageView(device,read64(colorTarget),0);
    vkDestroyImage(device,colorImage,0);
    vkDestroyBuffer(device,read64(vertices),0);if pixels!=0{vkDestroyBuffer(device,read64(pixels),0);}
    var i:i64=0;
    while i<get(allocations){vkFreeMemory(device,read64(allocations+8+i*8),0);i+=1;}
    vkDestroyDevice(device,0);vkDestroyInstance(instance,0);
}
fn capture(name:const u8[:]){
    let f=fopen(cs(name),cs("wb\0"));
    if f==0 {finish(9);}
    let h=record(0);
    put(h,0x4d42);put(h+4,width*height*4+54);put(h+12,54);put(h+16,40);
    put(h+20,width);put(h+24,0-height);put(h+28,2097153);
    fwrite(addr(h),1,2,f);fwrite(addr(h+4),1,52,f);
    fwrite(pixelMap,4,width*height,f);fclose(f);
}

// A coherent device-local aperture lets both mesh workers write directly
// to the frame slot. A device without a suitable heap keeps the staging path.
var mappedScene:bool=false;
fn mapSceneBuffer()->bool{
    if option("GOOSE_DIRECT_VERTICES\0",1)==0{return false;}
    var usage:i64=128|32;if rayMode!=0{usage=524449|131072;}
    let b=buffer(sceneBytes,usage);let h=read64(b);
    let mapped=tryLocalMapping(h,rayMode!=0);
    if mapped==0{vkDestroyBuffer(device,h,0);return false;}
    vertices=b;vertexMap=mapped;wide(b+16,vertexMap);
    puts(cs("Direct coherent device-local vertex writes\0"));return true;
}
// Return zero with the buffer still unbound when the aperture is unavailable.
fn tryLocalMapping(h:i64,addressable:bool)->i64{
    let req=record(0);
    vkGetBufferMemoryRequirements(device,h,addr(req));
    let ai=record(5);wide(ai+16,read64(req));
    if addressable{let f=record(1000060000);put(f+16,2);linkAt(ai+8,f);}
    let out=record(0);var i:i64=0;
    while i<get(memoryTypes){
        let index=i;i+=1;
        if (get(req+16)&(1<<index))==0 || (get(memoryTypes+4+index*8)&7)!=7{continue;}
        put(ai+24,index);
        if vkAllocateMemory(device,addr(ai),0,addr(out))!=0{continue;}
        let m=read64(out);
        if vkMapMemory(device,m,0,read64(req),0,addr(out))!=0{vkFreeMemory(device,m,0);continue;}
        check(vkBindBufferMemory(device,h,m,0));
        wide(allocations+8*get(allocations)+8,m);put(allocations,get(allocations)+1);
        return read64(out);
    }
    return 0;
}
