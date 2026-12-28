const bindLimit:i64=876544;
const paletteBase:i64=bindLimit*4;
const paletteStride:i64=49152;
const sourceBytes:i64=(paletteBase+2*paletteStride)*16;
var skinBounds:Joint[768];
var individualPigment:f64=0.0;
// Linear blend skinning. The bind mesh, two joint indices per vertex and
// two frame palettes live in one Vulkan storage buffer. The output is the
// scene vertex buffer already consumed by rasterization and ray queries.
struct Transform {u:Joint,v:Joint,w:Joint,p:Joint}
struct SkinJob {first:i64,count:i64,output:i64,palette:i64}
var skinJobs:SkinJob[768];var jobCount:i64=0;var paletteOffset:i64=0;
// Keep exact palette snapshots for small, self-contained rigs. The slot
// is identified by its physical vertex range, including single-scene mode.
var reuseSkin:bool=false;var savedRows:f32[4000];var savedRig:i64[40];var savedOutput:i64[80];
var savedCount:i64[2];var savedWorldEnd:i64[2];var savedSlot:i64=0;
var reuseLimit:i64=40;
var previousCount:i64=0;var reuseJob:bool[40];var reusedVertices:i64=0;
var hitSkipStart:i64=0;var hitSkipEnd:i64=0;var reusedHits:i64=0;
fn beginReuse(base:i64){
    savedSlot=0;if base!=0{savedSlot=1;}
    previousCount=savedCount[..][savedSlot];
    // A skipped acquire must never publish an unsubmitted palette.
    savedCount[savedSlot]=0;hitSkipStart=0;hitSkipEnd=0;
}
fn sameRig(index:i64,id:i64,output:i64,kind:i64,values:const f32[:])->bool{
    if index>=reuseLimit{return false;}
    let k=savedRig.len*savedSlot+index;
    if kind!=0 || values.len>100{
        savedRig[index]= -1;return false;
    }
    let key=(id<<8)+values.len;
    var same=savedRig[..][index]==key;
    savedRig[index]=key;
    var j:i64=0;while j<values.len{
        let p=index*100+j;
        if savedRows[..][p]!=values[j]{same=false;}
        savedRows[p]=values[j];j+=1;
    }
    // Both outputs refer to the same palette. Invalidate the other slot
    // immediately on any edit, even if the current submission is skipped.
    if !same{lastHitOutput[index]= -1;savedOutput[index]= -1;savedOutput[savedRig.len+index]= -1;}
    let valid=same && index<previousCount && savedOutput[..][k]==output;
    savedOutput[k]=output;
    return valid;
}
var transforms:Transform[224];var rows:f32[2692];
var bindWeights:f32[16384];
var skinSupported:bool=false;var skinReady:bool=false;var bindingMesh:bool=false;
var skinInput:i64=0;var skinMap:i64=0;var skinLayout:i64=0;var skinPipe:i64=0;
var skinSetLayout:i64=0;var skinSet:i64=0;var skinPool:i64=0;var skinSync:i64=0;var skinArgs:i64=0;
var bindingA:i64=0;var bindingB:i64=0;var weightMode:i64=0;
// Optional growth pivot in the bind mesh. Zero leaves the vertex unchanged.
var growthPivot:i64=0;var pivotWeight:f64=0.0;
fn beginGrowth(x:f64,z:f64){
    growthPivot=countV+1;pivotWeight=clamp((sqrt(x*x+z*z)-0.37)*0.37,0.0,1.0);
}
fn endGrowth(){growthPivot=0;}
var restStart:i64[37];var restCount:i64[37];var restUsed:i64=0;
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
var rampOrigin:Joint;var rampDirection:Joint;
fn bindRamp(a:i64,b:i64,start:Joint,end:Joint){
    let axis=vectorTo(start,end);
    rampOrigin=start;rampDirection=offsetJoint(joint(0.0,0.0,0.0),axis,1.0/maxf(0.000001,jdot(axis,axis)));
    bindPair(a,b,8);
}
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
    if weightMode==7{weight=clamp((sqrt(x*x+z*z)-0.37)*0.37,0.0,1.0);}
    if weightMode==8{weight=clamp(jdot(vectorTo(rampOrigin,joint(x,y,z)),rampDirection),0.0,1.0);}
    if growthPivot!=0{weight=pivotWeight;}
    if a<0 || b<0 || a>=224 || b>=224{finish(181);}
    bindWeights[i]=((a*3+1) as f32);bindWeights[i+1]=((b*3+1) as f32);
    bindWeights[i+2]=(weight*weight*(3.0-2.0*weight)) as f32;bindWeights[i+3]=growthPivot as f32;
}
var restPlain:bool[37];var jobPlain:bool[768];var batchModel:i64=0;
var mayTransmit:bool[37];
// Packed coat and scale coordinates can alter the output tag. Keep the
// same conservative test for instance opacity and per-joint glass bounds.
fn transmittingVertex(stream:const f32[:],k:i64)->bool{
    return !(stream[k+11]>= -2.5) || (stream[k+10]< -0.66 && stream[k]+0.63*stream[k+2]< -8.0);
}
fn transmittingMesh(stream:const f32[:],count:i64)->bool{
    var i:i64=0;while i<count{
        if transmittingVertex(stream,i*12){return true;}
        i+=1;
    }
    return false;
}
// Require a uniform response class per triangle. A flush can split a
// triangle, so the caller carries its last surface tag into the next page.
var lastBindMode:f64=0.0;
fn plainSurface(stream:const f32[:],count:i64,first:i64,previous:f64)->bool{
    var last=previous;
    var i:i64=0;while i<count{
        if !(stream[i*12+10]>= -0.49){return false;}
        if stream[i*12+3]< -15.0{return false;}
        let tag=stream[i*12+11] as f64;
        // Foliage and lava replace the feather pigment in the full shader.
        if !(tag<=0.49 || absf(tag-0.81)<0.001 || tag>=1.51){return false;}
        if (first+i)%3!=0 && tag!=last && !(cylindricalTag(last) && cylindricalTag(tag)){return false;}
        last=tag;
        i+=1;
    }
    return true;
}
var restVane:bool[37];var jobVane:bool[768];
fn vaneSurface(stream:const f32[:],count:i64,first:i64,previous:f64)->bool{
    var last=previous;var i:i64=0;while i<count{
        let tag=stream[i*12+11] as f64;
        if !(stream[i*12+10]>=0.0) || (tag!= -1.0 && tag!=0.0 && tag!=1.0){return false;}
        if (first+i)%3!=0 && tag!=last{return false;}
        last=tag;i+=1;
    }
    return true;
}
fn classifyBatch(){
    if (restPlain[..][batchModel] || restVane[..][batchModel]) && buffered>0{
        let first=countV-buffered-restStart[..][batchModel];
        if restVane[..][batchModel]{restVane[batchModel]=vaneSurface(data[..],buffered,first,lastBindMode);}
        if restPlain[..][batchModel]{restPlain[batchModel]=plainSurface(data[..],buffered,first,lastBindMode);}
        if paneOptics && transmittingMesh(data[..],buffered){restPlain[batchModel]=false;}
        lastBindMode=data[..][buffered*12-1] as f64;
    }
}
fn beginRest(id:i64){
    mayTransmit[id]=false;
    paneParts[id]=0;
    batchModel=id;restPlain[id]=true;restVane[id]=vanePipe!=0;
    if clipSkin!=0{beginBoxes(id);}
    countV=restUsed;buffered=0;dynamicBase=0;vertexMap=skinMap;bindingMesh=true;
    restStart[id]=restUsed;bindRigid(1);
}
fn endRest(id:i64){
    flushMesh();if clipSkin!=0{finishBoxes(id);}
    restCount[id]=countV-restStart[id];restUsed=countV;bindingMesh=false;
}
fn beginSkinFrame(){
    frameEyes=false;
    paneFirst= -1;paneEnd=0;
    beginPaneBounds(fixedBounds);
    volatileFirst= -1;
    if singleScene{
        awaitDraw();if inFlight{check(vkQueueWaitIdle(queue));}
        dynamicBase=0;
    }
    terrainEnd=0;poseBreak=false;jobCount=0;skinnedVertices=0;paletteOffset=paletteBase+slot*paletteStride;
    if reuseSkin{beginReuse(dynamicBase);}
}
fn queueSkin(id:i64,bones:i64,flash:f64){queueLitSkin(id,bones,flash,1.0);}
fn queueLitSkin(id:i64,bones:i64,flash:f64,emission:f64){
    let n=restCount[..][id];var size=bones*12+4;
    if natureKind==5{if bones!=2{finish(181);}size+=8;packTerrain();}
    if countV-staticCount+n>slotVertices{logNum("Skin range requested %ld\n\0",countV-staticCount+n);finish(11);}
    if jobCount>=768 || bones>224 || paletteOffset+size/4>paletteBase+(slot+1)*paletteStride{finish(181);}
    flushMesh();if countV+dynamicBase+n>sceneVertices || countV-staticCount+n>slotVertices{finish(11);}
    rows[0]=flash as f32;rows[1]=0.0;if silhouette{rows[1]=1.0;}rows[2]=individualPigment as f32;rows[3]=0.0;
    if emission!=1.0{rows[3]=(-emission) as f32;}
    if natureKind>0{rows[0]=autumn as f32;rows[1]=snowDepth as f32;rows[2]=wetness as f32;rows[3]=natureKind as f32;}
    if natureKind==1{rows[0]=climate.water as f32;rows[1]=groundPack as f32;rows[2]=climate.ice as f32;}
    if natureKind==5{rows[0]=(autumn*flash) as f32;rows[1]=groundPack as f32;}
    if natureKind==2 || natureKind==3{rows[1]=branchPack as f32;}
    if natureKind==2{rows[2]=leafMass as f32;}
    if natureKind==4{rows[1]=coatPack as f32;rows[2]=furDrift as f32;}
    if natureKind==6{rows[0]=sceneBend as f32;rows[1]=sceneTime as f32;}
    var i:i64=0;while i<bones{
        let m=transforms[..][i];let k=4+i*12;
        rows[k]=m.u.x as f32;rows[k+1]=m.v.x as f32;rows[k+2]=m.w.x as f32;rows[k+3]=m.p.x as f32;
        rows[k+4]=m.u.y as f32;rows[k+5]=m.v.y as f32;rows[k+6]=m.w.y as f32;rows[k+7]=m.p.y as f32;
        rows[k+8]=m.u.z as f32;rows[k+9]=m.v.z as f32;rows[k+10]=m.w.z as f32;rows[k+11]=m.p.z as f32;i+=1;
    }
    if clipSkin!=0 && clipGround && natureKind==1{
        tileDepression=trackDepthLimit();deepestTrack=maxf(deepestTrack,tileDepression);
    }
    if clipSkin!=0{poseBox(id,bones,jobCount);}
    if reuseSkin && jobCount<reuseLimit{
        reuseJob[jobCount]=sameRig(jobCount,id,countV+dynamicBase,natureKind,rows[..size]);
    }
    uploadVertices(skinMap+paletteOffset*16,rows[..size]);
    let root=transforms[..][0].p;var reach:f64=1.68;if id==0{reach=4.62;}
    if rayMode!=0 && refitPeriod>1{trackRoot(jobCount,transforms[..][0]);}
    skinBounds[jobCount]=joint(root.x,reach,root.z);
    jobPlain[jobCount]=restPlain[..][id];
    jobVane[jobCount]=natureKind==0 && !jobPlain[..][jobCount] && restVane[..][id];
    if mayTransmit[..][id]{
        includePane(countV+dynamicBase,n);
        if clearanceMode{
            if !paneRig || clipSkin==0 || !rigidPaneBounds(id,bones){panePose(jobCount);}
        }
    }
    skinJobs[jobCount]=SkinJob{first:restStart[..][id],count:n,output:countV+dynamicBase,palette:paletteOffset};
    jobCount+=1;paletteOffset+=size/4;countV+=n;skinnedVertices+=n;
    if jobCount>peakSkinJobs{peakSkinJobs=jobCount;}
}
fn dot4row(a:i64,b:i64)->i64{let k=fresh();op(5,148);word(3);word(k);word(a);word(b);return k;}
fn growAttached(vertex:i64,anchor:i64,mass:i64)->i64{
    let original=unpackRay(vertex);
    let done=fresh();let skip=fresh();pathBranch(above(anchor,0.5),done,skip);
    let index=integerOp(132,asIndex(subf(anchor,lit(1.0))),46);
    let origin=unpackRay(atVertex(index));
    let seed=ext(10,plus(scale(origin.x,1.739),scale(origin.z,2.117)));
    let open=ease(sat(scale(subf(mass,scale(seed,0.8)),5.0)));
    let offset=diff3(original,origin);
    let tip=sum3(origin,times3(offset,plus(lit(0.018),scale(open,0.982))));
    let p=pathMerge(tip,original,done,skip);
    return vector(p.x,p.y,p.z,lit(1.0));
}
fn skinKernel(params:i64,lane:i64,row:i64){
    let index=integerOp(128,asIndex(component(params,0)),lane);
    let src=integerOp(132,index,46);
    var vertex=integerOp(128,integerOp(132,asIndex(component(params,2)),46),lane);
    var palette=asIndex(component(params,3));
    if batchSkin{
        let steps=pushRow(1);let stride=asIndex(component(steps,0));
        var pitchV=asIndex(component(params,1));
        if stridedSkin{pitchV=integerOp(132,asIndex(component(steps,1)),46);}
        vertex=integerOp(128,vertex,integerOp(132,row,pitchV));
        palette=integerOp(128,palette,integerOp(132,row,stride));
    }
    let dest=integerOp(132,vertex,46);let tint=atVertex(palette);
    if warpCache{warpKernel(src,dest,tint);}
    let bind=atVertex(integerOp(128,index,asIndex(lit((3*bindLimit) as f64))));
    let sourcePoint=atVertex(src);let p=growAttached(sourcePoint,component(bind,3),component(tint,2));
    let rgb=atVertex(integerOp(128,src,44));let uv=atVertex(integerOp(128,src,45));
    let normal=vector(component(uv,0),component(uv,1),component(rgb,3),lit(0.0));
    let left=integerOp(128,palette,asIndex(component(bind,0)));let right=integerOp(128,palette,asIndex(component(bind,1)));
    let weight=component(bind,2);var xyz:i64[3];var ns:i64[3];var colors:i64[3];
    let wild=above(component(tint,3),0.5);let shadow=above(branchValue(lit(0.0),component(tint,1),wild),0.5);
    // Negative palette tags scale only emissive vertices before the hit cache is built.
    let glow=above(ext2(40,component(rgb,0),component(rgb,2)),1.43);
    let multiplier=branchValue(branchValue(scale(component(tint,3),-1.0),lit(1.0),glow),lit(1.0),above(scale(component(tint,3),-1.0),0.0));
    var i:i64=0;while i<3{
        let a=atVertex(integerOp(128,left,43+i));let b=atVertex(integerOp(128,right,43+i));
        xyz[i]=blend(dot4row(a,p),dot4row(b,p),weight);
        ns[i]=blend(dot4row(a,normal),dot4row(b,normal),weight);
        var dark:f64=0.039;if i==1{dark=0.027;}if i==2{dark=0.052;}
        let srcColor=plus(mulf(component(rgb,i),multiplier),branchValue(lit(0.0),component(tint,0),wild));
        colors[i]=branchValue(branchValue(srcColor,lit(dark),above(component(rgb,0),2.6)),srcColor,shadow);i+=1;
    }
    let n=norm(Ray{x:ns[0],y:ns[1],z:ns[2]});
    let mode=component(uv,3);var flat=above(ext(4,plus(mode,lit(1.0))),0.4);
    var w=lit(1.0);if smoothVanes{
        w=component(sourcePoint,3);flat=above(branchValue(ext(4,plus(mode,lit(1.0))),lit(0.0),above(w,0.0)),0.4);
    }
    let fieldKind=component(tint,3);
    let terrain=above(inv(ext(4,subf(fieldKind,lit(1.0)))),0.5);
    let groundCover=above(inv(ext(4,subf(fieldKind,lit(5.0)))),0.5);
    let sample=renderedGround(palette,xyz[0],xyz[2],groundCover);
    let depression=branchValue(sample.y,compactSoil(palette,xyz[0],xyz[2],terrain),groundCover);
    let surface=soilPhase(xyz[0],xyz[2],terrainGraph(xyz[0],xyz[2]),tint,terrain);
    let soil=subf(surface.x,depression);
    xyz[1]=branchValue(plus(sample.x,xyz[1]),branchValue(soil,xyz[1],terrain),groundCover);
    let length=sat(scale(subf(scale(component(uv,2),-1.0),lit(0.774)),23.80952));
    let tuft=above(inv(ext(4,subf(fieldKind,lit(4.0)))),0.5);
    let flex=mulf(sq(length),component(tint,2));
    xyz[0]=branchValue(plus(xyz[0],scale(flex,0.027)),xyz[0],tuft);
    xyz[1]=branchValue(subf(xyz[1],scale(mulf(flex,flex),0.012)),xyz[1],tuft);
    save4(probePtr(dest),vector(xyz[0],xyz[1],xyz[2],w));
    let foliage=above(inv(scale(ext(4,subf(mode,lit(0.81))),33.0)),0.5);
    let deciduous=above(branchValue(lit(1.0),inv(ext(4,subf(fieldKind,lit(2.0)))),groundCover),0.5);
    let turning=branchValue(branchValue(component(tint,0),lit(0.0),deciduous),lit(0.0),foliage);
    let cover=branchValue(lit(1.0),branchValue(lit(0.68),sat(plus(scale(n.y,1.42),lit(-0.33))),foliage),terrain);
    let winter=branchValue(mulf(mulf(component(tint,1),cover),inv(sat(scale(depression,2.4)))),lit(0.0),wild);
    colors[0]=blend(plus(colors[0],scale(turning,0.62)),lit(0.872),winter);
    colors[1]=blend(mulf(colors[1],inv(scale(turning,0.57))),lit(0.924),winter);
    colors[2]=blend(mulf(colors[2],inv(scale(turning,0.71))),lit(0.992),winter);
    // Encode bind-space surface coordinates in the two scalar material lanes.
    let scaled=above(scale(component(uv,2),-1.0),0.84);
    // Environmental rigs use this lane for moisture, growth or wind.
    let pigment=branchValue(lit(0.0),component(tint,2),wild);
    colors[0]=branchValue(mulf(colors[0],plus(lit(1.0),scale(pigment,0.31))),colors[0],scaled);
    colors[1]=branchValue(mulf(colors[1],plus(lit(1.0),scale(pigment,-0.13))),colors[1],scaled);
    colors[2]=branchValue(mulf(colors[2],plus(lit(1.0),scale(pigment,0.46))),colors[2],scaled);
    save4(probePtr(integerOp(128,dest,44)),vector(colors[0],colors[1],colors[2],branchValue(depression,branchValue(component(rgb,3),n.z,flat),terrain)));
    let restU=plus(component(p,0),scale(component(p,2),0.63));
    let restV=plus(component(p,1),scale(component(p,2),0.46));
    let underfur=above(inv(scale(ext(4,plus(component(uv,2),lit(0.78))),11.0)),0.5);
    let coatU=plus(lit(-1.0),scale(restU,0.065));let coatV=plus(lit(-0.76),scale(restV,0.009));
    let marker=plus(branchValue(lit(0.0),lit(-1.0),flat),scale(restU,0.16));
    let packed=plus(lit(-1.17),scale(restV,0.093));
    let attr=vector(branchValue(component(uv,0),n.x,flat),branchValue(component(uv,1),n.y,flat),branchValue(coatV,branchValue(packed,component(uv,2),scaled),underfur),branchValue(coatU,branchValue(marker,mode,scaled),underfur));
    save4(probePtr(integerOp(128,dest,45)),vector(branchValue(surface.y,component(attr,0),terrain),branchValue(surface.z,component(attr,1),terrain),component(attr,2),branchValue(lit(0.245),component(attr,3),terrain)));
}
var skinLocal:i64=0;var skinDirty:bool=true;
// Each dispatch row consumes one independent palette and writes one mesh.
// Never cross a cached range or the terrain-to-ground-cover dependency.
var interleaveSkin:bool=false;var batchSkin:bool=true;var skinCalls:i64=0;var groupedJobs:i64=0;var peakRows:i64=0;
var stridedSkin:bool=false;var spacedRows:i64=0;
fn skinRows(start:i64)->i64{
    let base=skinJobs[..][start];var count:i64=1;var stride:i64=0;
    var pitchV=base.count;
    while start+count<jobCount{
        let i=start+count;
        if i==terrainEnd || (reuseSkin && i<reuseLimit && reuseJob[..][i]){break;}
        let next=skinJobs[..][i];
        if next.first!=base.first || next.count!=base.count{break;}
        // The CPU can insert geometry between identical meshes. Preserve
        // these gaps without changing primitive addresses in the BLAS.
        if stridedSkin && count==1{
            pitchV=next.output-base.output;
            if pitchV<base.count || pitchV%3!=0 || pitchV/3>=16777216{break;}
        }
        if next.output!=base.output+count*pitchV{break;}
        if count==1{stride=next.palette-base.palette;}
        if stride<=0 || next.palette!=base.palette+stride*count{break;}
        count+=1;
    }
    return count;
}
fn prepareSkin(){
    let schedule=option("GOOSE_BATCH_SKIN\0",0);
    stridedSkin=schedule==3;spacedRows=0;
    batchSkin=schedule==1 || schedule==2 || stridedSkin;interleaveSkin=schedule==2;
    skinCalls=0;groupedJobs=0;peakRows=0;
    reuseSkin=skinSupported && option("GOOSE_REUSE_SKIN\0",1)!=0;
    reuseLimit=option("GOOSE_REUSE_LIMIT\0",savedRig.len);
    if reuseLimit<0 || reuseLimit>savedRig.len{reuseLimit=savedRig.len;}
    savedCount[0]=0;savedCount[1]=0;reusedVertices=0;reusedHits=0;
    hitSkipStart=0;hitSkipEnd=0;
    skinReady=false;if !skinSupported{return;}
    skinInput=buffer(sourceBytes,32|1);skinMap=bindResource(read64(skinInput),false);
    warpCache=option("GOOSE_WARP_CACHE\0",1)!=0;
    tightPlanes=option("GOOSE_TIGHT_PLANES\0",1)!=0;
    clipSkin=option("GOOSE_SKIN_CLIP\0",3);
    clipGround=option("GOOSE_GROUND_CLIP\0",1)!=0;
    bakeBirds();
    skinLocal=buffer(sourceBytes,32|2);bindStorage(read64(skinLocal),false,true);skinDirty=true;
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
        linkAt(wr+48,wr+64);wide(wr+64,read64(skinLocal));wide(wr+80,sourceBytes);
        if i==1{wide(wr+64,read64(output));wide(wr+80,sceneBytes);}
        vkUpdateDescriptorSets(device,1,addr(wr),0,0);i+=1;
    }
    let layout=record(30);put(layout+20,1);linkAt(layout+24,ds+40);
    put(layout+32,1);linkAt(layout+40,layout+48);put(layout+48,32);put(layout+56,16);
    if batchSkin{put(layout+56,32);}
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
    var first=paletteBase+slot*paletteStride;if skinDirty{first=0;skinDirty=false;}
    wide(copyRegion,first*16);wide(copyRegion+8,first*16);wide(copyRegion+16,(paletteOffset-first)*16);
    vkCmdCopyBuffer(commands,read64(skinInput),read64(skinLocal),1,addr(copyRegion));
    vkCmdPipelineBarrier(commands,4096,2048|4,0,1,addr(transferBarrier),0,0,0,0);
    vkCmdBindPipeline(commands,1,skinPipe);vkCmdBindDescriptorSets(commands,1,skinLayout,0,1,addr(skinSet),0,0);
    var run:i64=0;var stop:i64=0;
    var i:i64=0;while i<jobCount{
        let job=skinJobs[..][i];i+=1;
        if reuseSkin && i<=reuseLimit && reuseJob[..][i-1]{
            reusedVertices+=job.count;
            // Shared rows must also match the immediately preceding submission.
            let resident=!compactHits || lastHitOutput[..][i-1]==job.output-dynamicBase;
            if cacheHits && resident && job.output+job.count<=savedWorldEnd[..][savedSlot] && job.output+job.count<=movingEnd+dynamicBase{
                if job.output!=stop{run=job.output;}
                stop=job.output+job.count;
                if stop-run>hitSkipEnd-hitSkipStart{hitSkipStart=run;hitSkipEnd=stop;}
            }
            continue;
        }
        floatAt(skinArgs,job.first as f64);floatAt(skinArgs+4,job.count as f64);
        floatAt(skinArgs+8,(job.output/3) as f64);floatAt(skinArgs+12,job.palette as f64);
        var instances:i64=1;var bytes:i64=16;
        if batchSkin{
            instances=skinRows(i-1);var stride:i64=0;
            if instances>1{stride=skinJobs[..][i].palette-job.palette;}
            floatAt(skinArgs+16,stride as f64);bytes=32;
            if stridedSkin{
                var pitchV=job.count;
                if instances>1{pitchV=skinJobs[..][i].output-job.output;}
                if pitchV>job.count{spacedRows+=instances;}
                floatAt(skinArgs+20,(pitchV/3) as f64);
            }
            i+=instances-1;groupedJobs+=instances-1;
        }
        if instances>peakRows{peakRows=instances;}skinCalls+=1;
        vkCmdPushConstants(commands,skinLayout,32,0,bytes,addr(skinArgs));
        if interleaveSkin{vkCmdDispatch(commands,instances,(job.count+63)/64,1);}
        else{vkCmdDispatch(commands,(job.count+63)/64,instances,1);}
        if i==terrainEnd{vkCmdPipelineBarrier(commands,2048,2048|4,0,1,addr(skinSync),0,0,0,0);}
    }
    if reuseSkin{savedCount[savedSlot]=jobCount;savedWorldEnd[savedSlot]=movingEnd+dynamicBase;}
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

// A rigid bind mesh can use the scene warp directly. Preserve the material
// lanes and write the same vertex stream used by depth, shading and rays.
var warpCache:bool=false;
fn queueWarp(id:i64){
    let previous=natureKind;natureKind=6;
    worldRoot(0.0,0.0,0.0,1.0,0.0);queueSkin(id,1,0.0);natureKind=previous;
}
fn warpKernel(src:i64,dest:i64,tint:i64){
    let enabled=above(component(tint,3),5.5);let active=fresh();let done=fresh();
    op(3,247);word(done);word(0);op(4,250);word(enabled);word(active);word(done);
    op(2,248);word(active);
    let p=unpackRay(atVertex(src));let color=atVertex(integerOp(128,src,44));let uv=atVertex(integerOp(128,src,45));
    let amplitude=component(tint,0);let time=component(tint,1);
    let wave=plus(plus(scale(p.y,1.9),p.z),scale(time,1.5));
    let sway=plus(plus(scale(p.x,1.2),scale(p.z,0.7)),scale(time,1.9));
    let x=plus(p.x,mulf(amplitude,plus(scale(ext(13,wave),0.62),scale(p.z,0.088))));
    let y=plus(p.y,mulf(scale(amplitude,0.52),ext(13,sway)));
    let slope=mulf(scale(amplitude,0.62),ext(14,wave));let cross=mulf(scale(amplitude,0.52),ext(14,sway));
    let a=scale(slope,1.9);let b=plus(slope,scale(amplitude,0.088));let c=scale(cross,1.2);let d=scale(cross,0.7);
    let nx=component(uv,0);let ny=component(uv,1);let nz=component(color,3);
    let u=subf(nx,mulf(c,ny));let v=subf(ny,mulf(a,nx));
    let w=subf(subf(mulf(nz,inv(mulf(a,c))),mulf(b,u)),mulf(d,v));
    let normal=norm(Ray{x:u,y:v,z:w});
    let mode=component(uv,3);
    let smooth=above(branchValue(amplitude,lit(0.0),above(scale(mode,-1.0),0.5)),0.0);
    save4(probePtr(dest),vector(x,y,p.z,lit(1.0)));
    save4(probePtr(integerOp(128,dest,44)),vector(component(color,0),component(color,1),component(color,2),branchValue(normal.z,nz,smooth)));
    save4(probePtr(integerOp(128,dest,45)),vector(branchValue(normal.x,nx,smooth),branchValue(normal.y,ny,smooth),component(uv,2),mode));
    op(1,253);op(2,248);word(done);
}

// Rotate the local forward direction toward a perpendicular opening axis.
fn hingeFrame(pivot:Joint,forward:Joint,opening:Joint,angle:f64)->Transform{
    let f=unitJoint(forward);let d=bendPlane(f,opening);
    let s=sin(angle);let c=cos(angle)-1.0;let zero=joint(0.0,0.0,0.0);
    let a=offsetJoint(offsetJoint(zero,f,c),d,s);
    let b=offsetJoint(offsetJoint(zero,d,c),f,-s);
    var m=Transform{u:offsetJoint(offsetJoint(joint(1.0,0.0,0.0),a,f.x),b,d.x),v:offsetJoint(offsetJoint(joint(0.0,1.0,0.0),a,f.y),b,d.y),w:offsetJoint(offsetJoint(joint(0.0,0.0,1.0),a,f.z),b,d.z),p:zero};
    m.p=vectorTo(rotateBy(m,pivot),pivot);return m;
}
fn composePose(parent:Transform,child:Transform)->Transform{
    return Transform{u:rotateBy(parent,child.u),v:rotateBy(parent,child.v),w:rotateBy(parent,child.w),p:transformed(parent,child.p)};
}
