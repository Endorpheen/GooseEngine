var skinBounds:Joint[512];
var individualPigment:f64=0.0;
// Linear blend skinning. The bind mesh, two joint indices per vertex and
// two frame palettes live in one Vulkan storage buffer. The output is the
// scene vertex buffer already consumed by rasterization and ray queries.
struct Transform {u:Joint,v:Joint,w:Joint,p:Joint}
struct SkinJob {first:i64,count:i64,output:i64,palette:i64}
var skinJobs:SkinJob[512];var jobCount:i64=0;var paletteOffset:i64=0;
var transforms:Transform[224];var rows:f32[2692];
var bindWeights:f32[16384];
var skinSupported:bool=false;var skinReady:bool=false;var bindingMesh:bool=false;
var skinInput:i64=0;var skinMap:i64=0;var skinLayout:i64=0;var skinPipe:i64=0;
var skinSetLayout:i64=0;var skinSet:i64=0;var skinPool:i64=0;var skinSync:i64=0;var skinArgs:i64=0;
var bindingA:i64=0;var bindingB:i64=0;var weightMode:i64=0;
var restStart:i64[32];var restCount:i64[32];var restUsed:i64=0;
var skinnedVertices:i64=0;var peakSkinJobs:i64=0;
fn rotateBy(m:Transform,d:Joint)->Joint{
    return offsetJoint(offsetJoint(joint(m.u.x*d.x,m.u.y*d.x,m.u.z*d.x),m.v,d.y),m.w,d.z);
}
fn transformed(m:Transform,p:Joint)->Joint{return offsetJoint(m.p,rotateBy(m,p),1.0);}
fn worldRoot(x:f64,y:f64,z:f64,c:f64,s:f64){
    transforms[0]=Transform{u:joint(c,0.0,s),v:joint(0.0,1.0,0.0),w:joint(-s,0.0,c),p:joint(x,y,z)};
}
// Pivots are in bind coordinates. A child inherits the complete parent pose.
fn poseJoint(index:i64,parent:i64,pivot:Joint,delta:Joint,rx:f64,ry:f64,rz:f64,scaleX:f64,scaleY:f64){
    let a=transforms[..][parent];let cx=cos(rx);let sx=sin(rx);let cy=cos(ry);let sy=sin(ry);let cz=cos(rz);let sz=sin(rz);
    let u=joint(cz*cy*scaleX,sz*cy*scaleX,sy*scaleX);
    let v=joint((-cz*sy*sx-sz*cx)*scaleY,(cz*cx-sz*sy*sx)*scaleY,cy*sx*scaleY);
    let w=joint(-cz*sy*cx+sz*sx,-sz*sy*cx-cz*sx,cy*cx);
    var m=Transform{u:rotateBy(a,u),v:rotateBy(a,v),w:rotateBy(a,w),p:transformed(a,offsetJoint(pivot,delta,1.0))};
    m.p=offsetJoint(m.p,rotateBy(m,pivot),-1.0);transforms[index]=m;
}
fn bendJoint(index:i64,parent:i64,pivot:Joint,rx:f64,ry:f64,rz:f64){
    poseJoint(index,parent,pivot,joint(0.0,0.0,0.0),rx,ry,rz,1.0,1.0);
}
fn bindPair(a:i64,b:i64,mode:i64){bindingA=a;bindingB=b;weightMode=mode;}
fn bindRigid(id:i64){bindPair(id,id,0);}
fn weightVertex(i:i64,x:f64,y:f64,z:f64,v:f64){
    var a=bindingA;var b=bindingB;var weight:f64=0.0;
    if weightMode==1{weight=clamp(v,0.0,1.0);}
    if weightMode==2{
        let f=clamp(y/1.81*4.0,0.0,3.99999);a=1+(f as i64);b=a+1;weight=f-floor(f);
    }
    if weightMode==3{weight=clamp((-y-0.39)*1.71,0.0,1.0);}
    if weightMode==4{weight=clamp((y-0.012)/0.38,0.0,1.0);}
    if weightMode==5{weight=clamp((z-0.12)*2.6,0.0,1.0);}
    if weightMode==6{weight=clamp((1.82-y)*9.0,0.0,1.0);}
    if a<0 || b<0 || a>=224 || b>=224{finish(181);}
    bindWeights[i]=((a*3+1) as f32);bindWeights[i+1]=((b*3+1) as f32);
    bindWeights[i+2]=(weight*weight*(3.0-2.0*weight)) as f32;bindWeights[i+3]=0.0;
}
fn beginRest(id:i64){
    countV=restUsed;buffered=0;dynamicBase=0;vertexMap=skinMap;bindingMesh=true;
    restStart[id]=restUsed;bindRigid(1);
}
fn endRest(id:i64){
    flushMesh();restCount[id]=countV-restStart[id];restUsed=countV;bindingMesh=false;
}
fn beginSkinFrame(){
    if singleScene{
        awaitDraw();if inFlight{check(vkQueueWaitIdle(queue));}
        dynamicBase=0;
    }
    jobCount=0;skinnedVertices=0;paletteOffset=1048576+slot*49152;
}
fn queueSkin(id:i64,bones:i64,flash:f64){
    let n=restCount[..][id];let size=bones*12+4;
    if countV-staticCount+n>slotVertices{logNum("Skin range requested %ld\n\0",countV-staticCount+n);finish(11);}
    if jobCount>=512 || bones>224 || paletteOffset+size/4>1048576+(slot+1)*49152{finish(181);}
    flushMesh();if countV+dynamicBase+n>sceneVertices || countV-staticCount+n>slotVertices{finish(11);}
    rows[0]=flash as f32;rows[1]=0.0;if silhouette{rows[1]=1.0;}rows[2]=individualPigment as f32;rows[3]=0.0;
    var i:i64=0;while i<bones{
        let m=transforms[..][i];let k=4+i*12;
        rows[k]=m.u.x as f32;rows[k+1]=m.v.x as f32;rows[k+2]=m.w.x as f32;rows[k+3]=m.p.x as f32;
        rows[k+4]=m.u.y as f32;rows[k+5]=m.v.y as f32;rows[k+6]=m.w.y as f32;rows[k+7]=m.p.y as f32;
        rows[k+8]=m.u.z as f32;rows[k+9]=m.v.z as f32;rows[k+10]=m.w.z as f32;rows[k+11]=m.p.z as f32;i+=1;
    }
    uploadVertices(skinMap+paletteOffset*16,rows[..size]);
    let root=transforms[..][0].p;var reach:f64=1.68;if id==0{reach=4.62;}
    skinBounds[jobCount]=joint(root.x,reach,root.z);
    skinJobs[jobCount]=SkinJob{first:restStart[..][id],count:n,output:countV+dynamicBase,palette:paletteOffset};
    jobCount+=1;paletteOffset+=size/4;countV+=n;skinnedVertices+=n;
    if jobCount>peakSkinJobs{peakSkinJobs=jobCount;}
}
fn dot4row(a:i64,b:i64)->i64{let k=fresh();op(5,148);word(3);word(k);word(a);word(b);return k;}
fn skinKernel(params:i64){
    let index=integerOp(128,asIndex(component(params,0)),16);
    let src=integerOp(132,index,46);let dest=integerOp(132,integerOp(128,asIndex(component(params,2)),16),46);
    let palette=asIndex(component(params,3));let tint=atVertex(palette);
    let bind=atVertex(integerOp(128,index,asIndex(lit(786432.0))));
    let p=atVertex(src);let rgb=atVertex(integerOp(128,src,44));let uv=atVertex(integerOp(128,src,45));
    let normal=vector(component(uv,0),component(uv,1),component(rgb,3),lit(0.0));
    let left=integerOp(128,palette,asIndex(component(bind,0)));let right=integerOp(128,palette,asIndex(component(bind,1)));
    let weight=component(bind,2);var xyz:i64[3];var ns:i64[3];var colors:i64[3];
    let shadow=above(component(tint,1),0.5);
    var i:i64=0;while i<3{
        let a=atVertex(integerOp(128,left,43+i));let b=atVertex(integerOp(128,right,43+i));
        xyz[i]=blend(dot4row(a,p),dot4row(b,p),weight);
        ns[i]=blend(dot4row(a,normal),dot4row(b,normal),weight);
        var dark:f64=0.039;if i==1{dark=0.027;}if i==2{dark=0.052;}
        let srcColor=plus(component(rgb,i),component(tint,0));
        colors[i]=branchValue(branchValue(srcColor,lit(dark),above(component(rgb,0),2.6)),srcColor,shadow);i+=1;
    }
    let n=norm(Ray{x:ns[0],y:ns[1],z:ns[2]});
    let mode=component(uv,3);let flat=above(ext(4,plus(mode,lit(1.0))),0.4);
    save4(probePtr(dest),vector(xyz[0],xyz[1],xyz[2],lit(1.0)));
    save4(probePtr(integerOp(128,dest,44)),vector(colors[0],colors[1],colors[2],branchValue(component(rgb,3),n.z,flat)));
    // Encode bind-space surface coordinates in the two scalar material lanes.
    let scaled=above(scale(component(uv,2),-1.0),0.84);
    let pigment=component(tint,2);
    colors[0]=branchValue(mulf(colors[0],plus(lit(1.0),scale(pigment,0.31))),colors[0],scaled);
    colors[1]=branchValue(mulf(colors[1],plus(lit(1.0),scale(pigment,-0.13))),colors[1],scaled);
    colors[2]=branchValue(mulf(colors[2],plus(lit(1.0),scale(pigment,0.46))),colors[2],scaled);
    let restU=plus(component(p,0),scale(component(p,2),0.63));
    let restV=plus(component(p,1),scale(component(p,2),0.46));
    let marker=plus(branchValue(lit(0.0),lit(-1.0),flat),scale(restU,0.16));
    let packed=plus(lit(-1.17),scale(restV,0.093));
    save4(probePtr(integerOp(128,dest,45)),vector(branchValue(component(uv,0),n.x,flat),branchValue(component(uv,1),n.y,flat),branchValue(packed,component(uv,2),scaled),branchValue(marker,mode,scaled)));
}
var skinLocal:i64=0;var skinDirty:bool=true;
fn prepareSkin(){
    skinReady=false;if !skinSupported{return;}
    skinInput=buffer(18350080,32|1);skinMap=bindResource(read64(skinInput),false);
    bakeBirds();
    skinLocal=buffer(18350080,32|2);bindStorage(read64(skinLocal),false,true);skinDirty=true;
    let out=record(0);let sl=record(32);put(sl+20,2);linkAt(sl+24,sl+32);
    var i:i64=0;while i<2{let b=sl+32+i*24;put(b,i+1);put(b+4,7);put(b+8,1);put(b+12,32);i+=1;}
    check(vkCreateDescriptorSetLayout(device,addr(sl),0,addr(out)));skinSetLayout=read64(out);
    let dp=record(33);put(dp+20,1);put(dp+24,1);linkAt(dp+32,dp+40);put(dp+40,7);put(dp+44,2);
    check(vkCreateDescriptorPool(device,addr(dp),0,addr(out)));skinPool=read64(out);
    let ds=record(34);wide(ds+16,skinPool);put(ds+24,1);linkAt(ds+32,ds+40);wide(ds+40,skinSetLayout);
    skinSet=record(0);check(vkAllocateDescriptorSets(device,addr(ds),addr(skinSet)));
    let output=rayVertices;
    i=0;while i<2{
        let wr=record(35);wide(wr+16,read64(skinSet));put(wr+24,i+1);put(wr+32,1);put(wr+36,7);
        linkAt(wr+48,wr+64);wide(wr+64,read64(skinLocal));wide(wr+80,18350080);
        if i==1{wide(wr+64,read64(output));wide(wr+80,sceneBytes);}
        vkUpdateDescriptorSets(device,1,addr(wr),0,0);i+=1;
    }
    let layout=record(30);put(layout+20,1);linkAt(layout+24,ds+40);
    put(layout+32,1);linkAt(layout+40,layout+48);put(layout+48,32);put(layout+56,16);
    check(vkCreatePipelineLayout(device,addr(layout),0,addr(out)));skinLayout=read64(out);
    let module=buildRecordShader(true);let cp=record(29);put(cp+24,18);put(cp+44,32);
    wide(cp+48,module);wide(cp+56,cs("main\0"));wide(cp+72,skinLayout);
    check(vkCreateComputePipelines(device,0,1,addr(cp),0,addr(out)));skinPipe=read64(out);
    vkDestroyShaderModule(device,module,0);
    skinSync=record(46);put(skinSync+16,64);put(skinSync+20,32|4);skinArgs=record(0);
    logNum("Near reptile vertices %ld\n\0",restCount[2]);logNum("Far reptile vertices %ld\n\0",restCount[3]);
    skinReady=true;logNum("GPU skin bind vertices %ld\n\0",restUsed);
}
fn dispatchSkin(){
    if !skinReady || jobCount==0{return;}
    var first=1048576+slot*49152;if skinDirty{first=0;skinDirty=false;}
    wide(copyRegion,first*16);wide(copyRegion+8,first*16);wide(copyRegion+16,(paletteOffset-first)*16);
    vkCmdCopyBuffer(commands,read64(skinInput),read64(skinLocal),1,addr(copyRegion));
    vkCmdPipelineBarrier(commands,4096,2048|4,0,1,addr(transferBarrier),0,0,0,0);
    vkCmdBindPipeline(commands,1,skinPipe);vkCmdBindDescriptorSets(commands,1,skinLayout,0,1,addr(skinSet),0,0);
    var i:i64=0;while i<jobCount{
        let job=skinJobs[..][i];i+=1;
        floatAt(skinArgs,job.first as f64);floatAt(skinArgs+4,job.count as f64);
        floatAt(skinArgs+8,job.output as f64);floatAt(skinArgs+12,job.palette as f64);
        vkCmdPushConstants(commands,skinLayout,32,0,16,addr(skinArgs));
        vkCmdDispatch(commands,(job.count+63)/64,1,1);
    }
    var consumers:i64=4|2048|128;if rayMode!=0{consumers=consumers|33554432;}
    vkCmdPipelineBarrier(commands,2048,consumers,0,1,addr(skinSync),0,0,0,0);
}
fn closeSkin(){
    if !skinReady{return;}
    vkDestroyPipeline(device,skinPipe,0);vkDestroyPipelineLayout(device,skinLayout,0);
    vkDestroyDescriptorPool(device,skinPool,0);vkDestroyDescriptorSetLayout(device,skinSetLayout,0);
    vkDestroyBuffer(device,read64(skinLocal),0);
    vkDestroyBuffer(device,read64(skinInput),0);skinReady=false;
}
