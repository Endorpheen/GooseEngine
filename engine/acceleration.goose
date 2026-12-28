// Vulkan 1.2 acceleration structures. Native entry points come from the device.
extern fn vkGetBufferDeviceAddress(d:i64,info:i64)->i64;
extern fn vkGetPhysicalDeviceFeatures2(dev:i64,p:i64);
type GetSizes=c_fnptr(i64,i64,i64,i64,i64)->void;
type CreateAS=c_fnptr(i64,i64,i64,i64)->i32;
type DestroyAS=c_fnptr(i64,i64,i64)->void;
type GetASAddress=c_fnptr(i64,i64)->i64;
type BuildAS=c_fnptr(i64,i64,i64,i64)->void;
var rayMode:i64=0;
var rayLayout:i64=0;
var raySet:i64=0;
var rayPool:i64=0;
var structures:i64[5];
var asBuffers:i64[5];
var buildInfos:i64[5];
var buildRanges:i64[5];
var geometries:i64[5];
var accelerationAddresses:i64[5];
var plumeRays:bool=false;var plumeBuffer:i64=0;var reflectedCount:i64=0;
extern fn vkCmdCopyBuffer(cmd:i64,src:i64,dst:i64,num:i64,regions:i64);
var rayVertices:i64=0;var copyRegion:i64=0;var transferBarrier:i64=0;
var leafInput:i64=0;
var instanceBuffer:i64=0;
var workBuffer:i64=0;
var workBytes:i64=0;
var joinedBuilds:bool=false;var scratchNeeds:i64[5];
var joinedInfo:i64=0;var joinedRanges:i64=0;var savedBuildCalls:i64=0;
// Static and top-level builds run alone. The three dynamic structures
// may execute concurrently and must never alias each other's scratch.
fn scratchSpan(bytes:i64)->i64{return (bytes+4095)&(-4096);}
fn scratchOffset(id:i64)->i64{
    if !joinedBuilds || id<3{return 0;}
    let prefix=scratchSpan(scratchNeeds[..][1]);
    if id==3{return prefix;}
    return prefix+scratchSpan(scratchNeeds[..][3]);
}
fn appendBuild(slotIndex:i64,id:i64){
    // VkAccelerationStructureBuildGeometryInfoKHR is 80 bytes on x86-64.
    // Keep each current mode and source handle, including in-place refits.
    copyRecord(joinedInfo+slotIndex*80,buildInfos[..][id],80);
    linkAt(joinedRanges+slotIndex*8,buildRanges[..][id]);
}
var asBarrier:i64=0;
var firstBuild:bool=true;
var buildingAS:u64=0;
var supportedRT:bool=false;
// Keep a small, variable suffix out of the refittable triangle range.
const suffixLimit:i64=65536;
// Track a conservative interval of possible panes in the current slot.
// Ranges outside it can commit opaque hits without a shader candidate.
var opaqueRanges:bool=false;var paneFirst:i64= -1;var paneEnd:i64=0;
var opaqueSubmissions:i64=0;var opaqueTriangles:i64=0;
fn includePane(first:i64,n:i64){
    if paneFirst<0 || first<paneFirst{paneFirst=first;}
    if first+n>paneEnd{paneEnd=first+n;}
}
fn solidRange(first:i64,stop:i64)->bool{
    return paneFirst<0 || first>=paneEnd || stop<=paneFirst;
}
fn instanceOpacity(row:i64,first:i64,stop:i64){
    var flags:i64=0;
    if opaqueRanges && solidRange(first,stop){
        flags=4;opaqueSubmissions+=1;opaqueTriangles+=(stop-first)/3;
    }
    put(row+52,flags<<24);
}
// Equal vertex counts do not guarantee stable primitive identity. A producer
// that reorders triangles marks its first vertex before emitting any of them.
var volatileFirst:i64= -1;
fn changingTopology(){
    if volatileFirst<0{volatileFirst=countV+dynamicBase;}
}
fn refitBoundary(first:i64,end:i64)->i64{
    if refitPeriod<=1 || jobCount==0{return end;}
    let last=skinJobs[..][jobCount-1];var stop=last.output+last.count;
    if volatileFirst>=0 && volatileFirst<stop{stop=volatileFirst;}
    if stop>first && stop<end && end-stop<=suffixLimit*3{return stop;}
    return end;
}
var instanceRows:i64=0;var refitPeriod:i64=0;var refitAge:i64=0;
var automaticRefit:bool=false;
fn rebuildInterval(triangles:i64)->i64{
    // Amortize full builds only for large stable streams. Layout and pose
    // invalidation still apply on every frame, including the first update.
    if automaticRefit && triangles>=1650000{return 24;}
    return refitPeriod;
}
var refits:i64=0;var rebuilds:i64=0;var suffixBuilds:i64=0;
var previousJobs:i64=0;var previousTriangles:i64=0;
var previousLayout:i64[768];
var previousAxis:Joint[768];
var poseBreak:bool=false;var poseRebuilds:i64=0;
fn trackRoot(i:i64,m:Transform){
    let current=joint(m.u.x,m.p.y,m.u.z);
    if i<previousJobs{
        let last=previousAxis[..][i];let bounds=skinBounds[..][i];
        let dx=m.p.x-bounds.x;let dy=m.p.y-last.y;let dz=m.p.z-bounds.z;
        let du=current.x-last.x;let dv=current.z-last.z;
        if dx*dx+dy*dy+dz*dz>0.25 || du*du+dv*dv>0.09{poseBreak=true;}
    }
    previousAxis[i]=current;
}
fn refitAllowed(triangles:i64,first:i64)->bool{
    if refitPeriod<=1{return false;}
    let end=first+triangles*3;
    if volatileFirst>=0 && volatileFirst<end{
        // The volatile suffix exceeds capacity or fills the whole range.
        // Rebuild this frame and invalidate the next refit candidate.
        previousJobs=0;previousTriangles=0;refitAge=0;return false;
    }
    var same=previousTriangles==triangles;
    var i:i64=0;while i<jobCount{
        let job=skinJobs[..][i];
        if job.output>=end{break;}
        let key=(job.first<<32)+(job.output-first);
        if previousLayout[..][i]!=key{same=false;}
        previousLayout[i]=key;i+=1;
    }
    if previousJobs!=i{same=false;}
    previousJobs=i;previousTriangles=triangles;
    if same && i>0 && refitAge+1<rebuildInterval(triangles){
        if poseBreak{poseRebuilds+=1;refitAge=0;return false;}
        refitAge+=1;return true;
    }
    refitAge=0;return false;
}
fn rtProc(name:const u8[:])->u64{
    let p=vkGetDeviceProcAddr(device,cs(name));if p==0{puts(cs(name));finish(85);}return p;
}
fn rayFeatures(dc:i64,physical:i64,version:i64){
    contactSegments=option("GOOSE_CONTACT_SEGMENTS\0",1)!=0;
    wallTest=false;
    glassShadows=option("GOOSE_GLASS_SHADOWS\0",1)!=0;
    opaqueRanges=glassShadows && option("GOOSE_OPAQUE_RANGES\0",1)!=0;
    clearanceMode=false;lampTests=0;clearFrames=0;clearTotal=0.0;
    if contactSegments && opaqueRanges{clearanceMode=option("GOOSE_LAMP_CLEARANCE\0",1)!=0;}
    paneRig=clearanceMode && option("GOOSE_PANE_RIG\0",1)!=0;panePoses=0;
    opaqueSubmissions=0;opaqueTriangles=0;
    contactReflections=option("GOOSE_CONTACT_REFLECTIONS\0",1)!=0;
    reverseLight=option("GOOSE_REVERSE_LIGHT\0",1)!=0;
    stopDarkPaths=option("GOOSE_ZERO_PATHS\0",1)!=0;
    rayMode=option("GOOSE_RT\0",settings[14]);
    probeGI=rayMode==4;if probeGI{rayMode=1;}
    plumeRays=rayMode>=2 && option("GOOSE_FIRE_RAYS\0",1)!=0;
    var cacheDefault:i64=0;if rayMode==3{cacheDefault=1;}
    cacheHits=rayMode>=2 && option("GOOSE_HIT_CACHE\0",cacheDefault)!=0;
    if rayMode<0 || rayMode>3{finish(85);}
    supportedRT=false;
    if version>=4202496{
        let f=record(1000059000);cursor+=256;
        let rq=record(1000348013);let acc=record(1000150013);let bda=record(1000257000);
        linkAt(f+8,rq);linkAt(rq+8,acc);linkAt(acc+8,bda);
        vkGetPhysicalDeviceFeatures2(physical,addr(f));
        supportedRT=get(rq+16)!=0 && get(acc+16)!=0 && get(bda+16)!=0;
    }
    if rayMode==0{return;}
    if !supportedRT && getenv(cs("GOOSE_RT\0"))==0{settings[14]=0;rayMode=0;probeGI=false;cacheHits=false;puts(cs("Saved ray mode unavailable on this device, using raster.\0"));return;}
    if !supportedRT{puts(cs("Vulkan ray queries unavailable for requested GOOSE_RT mode\0"));finish(85);}
    wallTest=contactSegments && option("GOOSE_LAMP_WALL\0",1)!=0;
    indexedWalls=option("GOOSE_WALL_INDEX\0",1)!=0;
    let rq=record(1000348013);let acc=record(1000150013);let bda=record(1000257000);
    linkAt(dc+8,rq);linkAt(rq+8,acc);linkAt(acc+8,bda);
    put(rq+16,1);put(acc+16,1);put(bda+16,1);
    let list=record(0);let n=get(dc+48);
    if n>0{copyRecord(list,read64(dc+56)-addr(0),8*n);}
    wide(list+8*n,cs("VK_KHR_ray_query\0"));
    wide(list+8*n+8,cs("VK_KHR_acceleration_structure\0"));
    wide(list+8*n+16,cs("VK_KHR_deferred_host_operations\0"));
    put(dc+48,n+3);linkAt(dc+56,list);
    logNum("Hardware ray query mode %ld\n\0",rayMode);
}
fn gpuPointer(h:i64)->i64{
    let i=record(1000244001);wide(i+16,h);return vkGetBufferDeviceAddress(device,addr(i));
}
fn rtBuffer(bytes:i64,usage:i64,host:bool)->i64{
    let b=buffer(bytes,usage|131072);let h=read64(b);let req=record(0);
    vkGetBufferMemoryRequirements(device,h,addr(req));
    var mask:i64=1;if host{mask=6;}
    var i:i64=0;
    while i<get(memoryTypes){
        if (get(req+16)&(1<<i))!=0 && (get(memoryTypes+4+i*8)&mask)==mask{break;}
        i+=1;
    }
    if i==get(memoryTypes){finish(86);}
    let ai=record(5);wide(ai+16,read64(req));put(ai+24,i);
    let f=record(1000060000);put(f+16,2);linkAt(ai+8,f);
    let out=record(0);check(vkAllocateMemory(device,addr(ai),0,addr(out)));
    let m=read64(out);wide(allocations+8*get(allocations)+8,m);put(allocations,get(allocations)+1);
    check(vkBindBufferMemory(device,h,m,0));
    if host{check(vkMapMemory(device,m,0,read64(req),0,addr(out)));wide(b+16,read64(out));}
    return b;
}
// Prefer faster traversal when a dense path workload can amortize the
// extra build cost. Keep the same flags for sizing, builds and refits.
var traceBuild:bool=false;
fn preferTraversal(mode:i64,pixels:i64,period:i64,requested:i64)->bool{
    if requested>=0{return requested!=0;}
    return mode==3 && pixels>=3840*2160 && period>1;
}
fn structureFlags(index:i64,prefer:bool,period:i64)->i64{
    if index!=1 && index!=3{return 4;}
    var flags:i64=8;if prefer{flags=4;}
    if index==1 && period>1{flags=flags|1;}
    return flags;
}
fn makeStructure(index:i64,start:i64,primitives:i64){
    let sizes=unsafe_c_fnptr<GetSizes>(unsafe_c_ptr<c_ptr<void>>(rtProc("vkGetAccelerationStructureBuildSizesKHR\0")));
    let create=unsafe_c_fnptr<CreateAS>(unsafe_c_ptr<c_ptr<void>>(rtProc("vkCreateAccelerationStructureKHR\0")));
    let address=unsafe_c_fnptr<GetASAddress>(unsafe_c_ptr<c_ptr<void>>(rtProc("vkGetAccelerationStructureDeviceAddressKHR\0")));
    let top=index==2;
    let geo=record(1000150006);geometries[index]=geo;
    put(geo+88,1);
    var kind:i64=1;
    if top{
        kind=0;put(geo+16,2);put(geo+24,1000150004);wide(geo+48,gpuPointer(read64(instanceBuffer)));
    }else if index==4{
        put(geo+16,1);put(geo+24,1000150003);wide(geo+40,gpuPointer(read64(plumeBuffer)));
        wide(geo+48,64);put(geo+88,2);
    }else{
        if glassShadows{put(geo+88,3);if opaqueRanges{put(geo+88,2);}}
        put(geo+24,1000150005);put(geo+40,106);wide(geo+48,leafInput+start*48);
        wide(geo+56,48);put(geo+64,primitives*3-1);put(geo+68,1000165000);
    }
    let bi=record(1000150000);buildInfos[index]=bi;
    put(bi+16,kind);put(bi+20,structureFlags(index,traceBuild,refitPeriod));
    put(bi+48,1);linkAt(bi+56,geo);
    let r=record(primitives);linkAt(r+16,r);buildRanges[index]=r;
    let sz=record(1000150020);sizes(device,1,addr(bi),addr(r),addr(sz));
    var required=read64(sz+32);
    if index==1 && refitPeriod>1 && read64(sz+24)>required{required=read64(sz+24);}
    scratchNeeds[index]=required;
    let stop=scratchOffset(index)+required;
    if stop>workBytes{workBytes=stop;}
    let bufferInfo=rtBuffer(read64(sz+16),1048576,false);
    asBuffers[index]=read64(bufferInfo);
    let ci=record(1000150017);wide(ci+24,read64(bufferInfo));wide(ci+40,read64(sz+16));put(ci+48,kind);
    let out=record(0);check(create(device,addr(ci),0,addr(out)));
    structures[index]=read64(out);wide(bi+40,read64(out));
    let ad=record(1000150002);wide(ad+16,read64(out));accelerationAddresses[index]=address(device,addr(ad));
}
fn accelerationInit(){
    firstBuild=true;workBytes=0;
    joinedBuilds=option("GOOSE_JOIN_BLAS\0",1)!=0;savedBuildCalls=0;
    compactHits=cacheHits && !singleScene && option("GOOSE_COMPACT_HITS\0",1)!=0;
    if compactHits{hitBytes=((staticCount+slotVertices)/3)*32;}
    if cacheHits{logNum("Hit table bytes %ld\n\0",hitBytes);}
    automaticRefit=getenv(cs("GOOSE_REFIT\0"))==0;
    refitPeriod=option("GOOSE_REFIT\0",4);poseRebuilds=0;
    previousJobs=0;previousTriangles=0;refitAge=0;refits=0;rebuilds=0;suffixBuilds=0;
    groupCopies=option("GOOSE_COPY_REGIONS\0",1)!=0;sceneCopies=0;sceneRanges=0;
    copyRegion=record(0);transferBarrier=record(46);put(transferBarrier+16,4096);put(transferBarrier+20,32|4|64);
    var auditUsage:i64=0;if auditGround || auditArmor{auditUsage=1;}
    if rayMode==0{
        rayVertices=vertices;
        if !mappedScene{rayVertices=buffer(sceneBytes,128|32|2|auditUsage);bindStorage(read64(rayVertices),false,true);}
        return;
    }
    traceBuild=preferTraversal(rayMode,width*height,refitPeriod,option("GOOSE_BUILD_TRACE\0",-1));
    logNum("Dynamic BLAS build flags %ld\n\0",structureFlags(1,traceBuild,refitPeriod));
    buildingAS=rtProc("vkCmdBuildAccelerationStructuresKHR\0");
    rayVertices=vertices;if !mappedScene{rayVertices=rtBuffer(sceneBytes,524322|128|auditUsage,false);}
    leafInput=gpuPointer(read64(rayVertices));
    makeStructure(0,3,(staticCount-3)/3);
    makeStructure(1,staticCount,slotVertices/3);
    makeStructure(3,staticCount,suffixLimit);
    var slots:i64=3;
    if plumeRays{
        slots=4;plumeBuffer=rtBuffer(256*64,524288|32,true);
        makeStructure(4,0,256);
    }
    instanceBuffer=rtBuffer(slots*64,524288,true);
    let entries=record(0);instanceRows=entries;var i:i64=0;
    while i<slots{
        let p=entries+i*64;
        floatAt(p,1.0);floatAt(p+20,1.0);floatAt(p+40,1.0);
        var index=i;if i>=2{index=i+1;}
        put(p+48,16777217);wide(p+56,accelerationAddresses[index]);i+=1;
    }
    makeStructure(2,0,slots);
    if joinedBuilds{joinedInfo=record(0);joinedRanges=record(0);}
    logNum("AS scratch bytes %ld\n\0",workBytes);
    workBuffer=rtBuffer(workBytes+4096,32,false);
    let scratch=(gpuPointer(read64(workBuffer))+4095)&(-4096);
    i=0;while i<=slots{wide(buildInfos[i]+72,scratch+scratchOffset(i));i+=1;}
    asBarrier=record(46);put(asBarrier+16,4194304);put(asBarrier+20,6291456);
    let out=record(0);
    let sl=record(32);put(sl+20,2);linkAt(sl+24,sl+32);
    put(sl+36,1000150000);put(sl+40,1);put(sl+44,16);
    put(sl+56,1);put(sl+60,7);put(sl+64,1);put(sl+68,16);
    if probeGI || cacheHits{put(sl+20,3);put(sl+44,48);put(sl+68,48);put(sl+80,2);put(sl+84,7);put(sl+88,1);put(sl+92,48);}
    if plumeRays{
        let entry=sl+32+get(sl+20)*24;put(sl+20,get(sl+20)+2);
        put(entry,3);put(entry+4,7);put(entry+8,1);put(entry+12,16);
        put(entry+24,4);put(entry+28,1);put(entry+32,1);put(entry+36,16);
    }
    check(vkCreateDescriptorSetLayout(device,addr(sl),0,addr(out)));rayLayout=read64(out);
    let dp=record(33);put(dp+20,1);put(dp+24,2);linkAt(dp+32,dp+40);
    put(dp+40,1000150000);put(dp+44,1);put(dp+48,7);put(dp+52,1);
    if probeGI || cacheHits{put(dp+52,2);}
    if plumeRays{put(dp+52,get(dp+52)+1);put(dp+24,3);put(dp+56,1);put(dp+60,1);}
    check(vkCreateDescriptorPool(device,addr(dp),0,addr(out)));rayPool=read64(out);
    let ds=record(34);wide(ds+16,rayPool);put(ds+24,1);linkAt(ds+32,ds+40);wide(ds+40,rayLayout);
    raySet=record(0);check(vkAllocateDescriptorSets(device,addr(ds),addr(raySet)));
    let wr=record(35);wide(wr+16,read64(raySet));put(wr+32,1);put(wr+36,1000150000);
    let ac=record(1000150007);put(ac+16,1);linkAt(ac+24,ac+32);wide(ac+32,structures[2]);linkAt(wr+8,ac);
    vkUpdateDescriptorSets(device,1,addr(wr),0,0);
    let bw=record(35);wide(bw+16,read64(raySet));put(bw+24,1);put(bw+32,1);put(bw+36,7);
    linkAt(bw+48,bw+64);wide(bw+64,read64(rayVertices));wide(bw+80,sceneBytes);
    vkUpdateDescriptorSets(device,1,addr(bw),0,0);
    if cacheHits{hitBuffer=rtBuffer(hitBytes,32,false);put(bw+24,2);wide(bw+64,read64(hitBuffer));wide(bw+80,hitBytes);vkUpdateDescriptorSets(device,1,addr(bw),0,0);}
    if probeGI{probeBuffer=rtBuffer(180224,32,false);put(bw+24,2);wide(bw+64,read64(probeBuffer));wide(bw+80,180224);vkUpdateDescriptorSets(device,1,addr(bw),0,0);}
    if plumeRays{
        put(bw+24,3);wide(bw+64,read64(plumeBuffer));wide(bw+80,256*64);
        vkUpdateDescriptorSets(device,1,addr(bw),0,0);
        put(bw+24,4);put(bw+36,1);wide(bw+48,0);linkAt(bw+40,bw+64);
        wide(bw+64,vaporSampler);wide(bw+72,vaporView);put(bw+80,5);
        vkUpdateDescriptorSets(device,1,addr(bw),0,0);
    }
}
fn traceSetIndex()->i64{if compilingProbes{return 0;}if shadowed(){return 1;}return 0;}
// Draw from the same device-local copy used for acceleration builds.
// The uploaded tail includes first-person geometry, HUD and volume proxies,
// while only the world prefix through movingEnd participates in ray queries.
fn bindSceneVertices(){
    let source=rayVertices;
    vkCmdBindVertexBuffers(commands,0,1,addr(source),addr(source+8));
}
// Ten VkBufferCopy entries fit in the existing 256-byte transfer record.
// Vulkan consumes the array during command recording. The skin upload
// can reuse it once all scene ranges have been submitted.
const maxCopyRanges:i64=10;
var groupCopies:bool=true;var sceneCopies:i64=0;var sceneRanges:i64=0;
fn appendSceneRange(count:i64,first:i64,end:i64)->i64{
    if first==end{return count;}
    if first<0 || first>end || end>sceneVertices || count<0 || count>=maxCopyRanges{finish(181);}
    let region=copyRegion+count*24;
    wide(region,first*48);wide(region+8,first*48);wide(region+16,(end-first)*48);
    return count+1;
}
fn submitSceneRanges(count:i64){
    if count==0{return;}
    vkCmdCopyBuffer(commands,read64(vertices),read64(rayVertices),count,addr(copyRegion));
    sceneCopies+=1;sceneRanges+=count;
}
fn queueSceneRange(count:i64,first:i64,end:i64)->i64{
    let n=appendSceneRange(count,first,end);
    if n==maxCopyRanges || !groupCopies{submitSceneRanges(n);return 0;}
    return n;
}
fn rebuildAcceleration(){
    if !mappedScene{
        var pending:i64=0;if firstBuild{pending=queueSceneRange(pending,0,staticCount);}
        // Skip the ranges produced in place by the compute skinning pass.
        var first=staticCount+dynamicBase;var j:i64=0;while j<jobCount{
            let job=skinJobs[..][j];pending=queueSceneRange(pending,first,job.output);first=job.output+job.count;j+=1;
        }
        submitSceneRanges(queueSceneRange(pending,first,countV+dynamicBase));
        var stages:i64=4|128;if skinSupported{stages=stages|2048;}if rayMode!=0{stages=stages|33554432;}
        vkCmdPipelineBarrier(commands,4096,stages,0,1,addr(transferBarrier),0,0,0,0);
    }
    if stampCount>=18{stageMark(12);}
    dispatchSkin();
    if rayMode==0{firstBuild=false;return;}
    if stampCount>=18{stageMark(13);}
    let build=unsafe_c_fnptr<BuildAS>(unsafe_c_ptr<c_ptr<void>>(buildingAS));
    updateHitCache();
    if stampCount>=18{stageMark(14);}
    let start=staticCount+dynamicBase;
    let end=movingEnd+dynamicBase;
    let split=refitBoundary(start,end);
    let triangles=(split-start)/3;
    wide(geometries[1]+48,leafInput+start*48);put(buildRanges[1],triangles);
    let update=refitAllowed(triangles,start);
    if update{
        put(buildInfos[1]+24,1);wide(buildInfos[1]+32,structures[1]);refits+=1;
    }else{
        put(buildInfos[1]+24,0);wide(buildInfos[1]+32,0);rebuilds+=1;
    }
    // Custom indices address the same triangle stream as the hit shader.
    if end/3>=16777216{finish(181);}
    put(instanceRows+112,16777216+hitTriangle(start,dynamicBase));
    instanceOpacity(instanceRows+64,start,split);
    var instances:i64=2;
    if split<end{
        instances=3;suffixBuilds+=1;
        wide(geometries[3]+48,leafInput+split*48);put(buildRanges[3],(end-split)/3);
        put(instanceRows+176,16777216+hitTriangle(split,dynamicBase));wide(instanceRows+184,accelerationAddresses[3]);
        instanceOpacity(instanceRows+128,split,end);
    }
    if plumeRays{
        uploadPlumes();
        if reflectedCount>0{
            let row=instanceRows+64*instances;
            put(row+52,0);
            put(row+48,33554432);wide(row+56,accelerationAddresses[4]);instances+=1;
            put(buildRanges[4],reflectedCount);
            if !joinedBuilds{
                build(commands,1,addr(buildInfos[4]),addr(buildRanges[4]+16));
                vkCmdPipelineBarrier(commands,33554432,33556608,0,1,addr(asBarrier),0,0,0,0);
            }
        }
    }
    put(buildRanges[2],instances);
    memcpy(read64(instanceBuffer+16),addr(instanceRows),instances*64);
    packLampRadius();
    var i:i64=1;if firstBuild{i=0;firstBuild=false;}
    while i<3{
        if stampCount>=18 && i==1{stageMark(15);}
        if stampCount>=18 && i==2{stageMark(16);}
        if i==2 && split<end && !joinedBuilds{
            build(commands,1,addr(buildInfos[3]),addr(buildRanges[3]+16));
            vkCmdPipelineBarrier(commands,33554432,33556608,0,1,addr(asBarrier),0,0,0,0);
        }
        if stampCount>=18 && i==2{stageMark(17);}
        if i==1 && joinedBuilds && instances>2{
            appendBuild(0,1);
            if split<end{appendBuild(1,3);}
            if plumeRays && reflectedCount>0{appendBuild(instances-2,4);}
            build(commands,instances-1,addr(joinedInfo),addr(joinedRanges));
            savedBuildCalls+=instances-2;
        }else{build(commands,1,addr(buildInfos[i]),addr(buildRanges[i]+16));}
        vkCmdPipelineBarrier(commands,33554432,33556608,0,1,addr(asBarrier),0,0,0,0);
        i+=1;
    }
}
fn releaseAcceleration(){
    if rayMode==0{if !mappedScene{vkDestroyBuffer(device,read64(rayVertices),0);}return;}
    let destroy=unsafe_c_fnptr<DestroyAS>(unsafe_c_ptr<c_ptr<void>>(rtProc("vkDestroyAccelerationStructureKHR\0")));
    vkDestroyDescriptorPool(device,rayPool,0);vkDestroyDescriptorSetLayout(device,rayLayout,0);
    var i:i64=4;if plumeRays{i=5;}
    while i>0{i-=1;destroy(device,structures[i],0);vkDestroyBuffer(device,asBuffers[i],0);}
    if plumeRays{vkDestroyBuffer(device,read64(plumeBuffer),0);}
    if !mappedScene{vkDestroyBuffer(device,read64(rayVertices),0);}
    vkDestroyBuffer(device,read64(instanceBuffer),0);vkDestroyBuffer(device,read64(workBuffer),0);
}
