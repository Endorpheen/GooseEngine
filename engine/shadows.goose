var shiftedShadow:bool=false;
var interiorPass:bool=false;var casterSkip:i64=0;
var positionShadows:bool=true;
// Orthographic light space with receiver height as the depth axis.
var makingDepth:bool=false;
var lightSize:i64=0;
var lightDepth:i64=0;
var lightPass:i64=0;
var lightPipe:i64=0;
var lightLayout:i64=0;
var lightFrame:i64=0;
var lightInfo:i64=0;
var lightMatrix:i64=0;
var lightSampler:i64=0;
var lightSet:i64=0;
var lightSetLayout:i64=0;
var lightPool:i64=0;
var casterEnd:i64=0;
var movingEnd:i64=0;
var activeShadows:i64=0;
fn shadowed()->bool{return activeShadows>0;}
fn shadowTarget(){
    positionShadows=option("GOOSE_POSITION_SHADOWS\0",1)!=0;
    lightGrid=option("GOOSE_LIGHT_GRID\0",1)!=0;
    activeShadows=settings[4];
    if !shadowed(){return;}
    let currentW=width;let currentH=height;
    lightSize=1024;if settings[4]==2{lightSize=2048;}if settings[4]==3{lightSize=4096;}
    width=lightSize;height=lightSize;
    lightDepth=target(126,39,2);
    let a=record(0);put(a+4,126);put(a+8,1);put(a+12,1);put(a+20,2);put(a+24,1);put(a+32,4);
    let ref=record(0);put(ref+4,3);
    let sub=record(0);linkAt(sub+48,ref);
    let dep=record(0);put(dep+4,4294967295);put(dep+8,768);put(dep+12,128);put(dep+16,1024);put(dep+20,32);
    let rp=record(38);put(rp+20,1);linkAt(rp+24,a);put(rp+32,1);linkAt(rp+40,sub);put(rp+48,1);linkAt(rp+56,dep);
    let out=record(0);
    check(vkCreateRenderPass(device,addr(rp),0,addr(out)));lightPass=read64(out);
    let fb=record(37);wide(fb+24,lightPass);put(fb+32,1);linkAt(fb+40,lightDepth);put(fb+48,width);put(fb+52,height);put(fb+56,1);
    check(vkCreateFramebuffer(device,addr(fb),0,addr(out)));lightFrame=read64(out);
    makingDepth=true;renderPass=lightPass;graphics();lightLayout=layoutHandle;lightPipe=pipeline;makingDepth=false;
    var k:i64=1;while k<3{
        let map=target(126,39,2);sunMap[k]=map;linkAt(fb+40,map);
        check(vkCreateFramebuffer(device,addr(fb),0,addr(out)));sunFrame[k]=read64(out);k+=1;
    }
    width=currentW;height=currentH;
    lightInfo=record(43);wide(lightInfo+16,lightPass);wide(lightInfo+24,lightFrame);
    put(lightInfo+40,lightSize);put(lightInfo+44,lightSize);put(lightInfo+48,1);linkAt(lightInfo+56,lightInfo+64);floatAt(lightInfo+64,1.0);
    prepareStaticDepth(rp,a);
    lightMatrix=record(0);
    floatAt(lightMatrix,1.0/39.0);floatAt(lightMatrix+4,0.65/39.0);
    floatAt(lightMatrix+20,0.57/51.0);floatAt(lightMatrix+24,1.0/51.0);
    floatAt(lightMatrix+36,-0.0625);floatAt(lightMatrix+44,0.875);floatAt(lightMatrix+60,1.0);
    let s=record(31);put(s+20,1);put(s+24,1);put(s+32,2);put(s+36,2);put(s+40,2);put(s+56,1);put(s+60,3);
    check(vkCreateSampler(device,addr(s),0,addr(out)));lightSampler=read64(out);
    let sl=record(32);put(sl+20,4);linkAt(sl+24,sl+32);put(sl+36,1);put(sl+40,1);put(sl+44,16);
    k=1;while k<3{let offset=sl+32+k*24;copyRecord(offset,sl+32,24);put(offset,k);k+=1;}
    stageViewport=record(0);lightingBuffer=buffer(lightWords*4,16);lightingMap=bindResource(read64(lightingBuffer),false);
    put(sl+104,3);put(sl+108,6);put(sl+112,1);put(sl+116,16);
    check(vkCreateDescriptorSetLayout(device,addr(sl),0,addr(out)));lightSetLayout=read64(out);
    let dp=record(33);put(dp+20,1);put(dp+24,2);linkAt(dp+32,dp+40);put(dp+40,1);put(dp+44,3);put(dp+48,6);put(dp+52,1);
    check(vkCreateDescriptorPool(device,addr(dp),0,addr(out)));lightPool=read64(out);
    let ds=record(34);wide(ds+16,lightPool);put(ds+24,1);linkAt(ds+32,ds+40);wide(ds+40,lightSetLayout);
    lightSet=record(0);check(vkAllocateDescriptorSets(device,addr(ds),addr(lightSet)));
    let wr=record(35);wide(wr+16,read64(lightSet));put(wr+32,1);put(wr+36,1);
    linkAt(wr+40,wr+64);wide(wr+64,lightSampler);wide(wr+72,read64(lightDepth));put(wr+80,4);
    vkUpdateDescriptorSets(device,1,addr(wr),0,0);
    sunMap[0]=lightDepth;sunFrame[0]=lightFrame;skyInitialized=false;
    k=1;while k<3{put(wr+24,k);wide(wr+72,read64(sunMap[k]));vkUpdateDescriptorSets(device,1,addr(wr),0,0);k+=1;}
    put(wr+24,3);put(wr+36,6);wide(wr+40,0);linkAt(wr+48,wr+88);wide(wr+88,read64(lightingBuffer));wide(wr+104,lightWords*4);
    vkUpdateDescriptorSets(device,1,addr(wr),0,0);
}
// Horizontal travel per metre of elevation. Use one basis for shadow
// rasterization, receiver lookup and the indoor directional BRDF.
const roomSlopeX:f64=1.12;const roomSlopeZ:f64=2.45;
const roomSpanX:f64=9.0;const roomSpanZ:f64=15.0;
fn roomDirection()->Joint{return unitJoint(joint(-roomSlopeX,1.0,roomSlopeZ));}
fn renderShadow(){
    if shadowed() && renderProjectors(){return;}
    if shadowed() && renderSolarMaps(){return;}
    let shift=eyeX>34.0 && !interiorPass;
    if shiftedShadow!=shift{shiftedShadow=shift;staticReady=false;}
    if !shadowed(){return;}
    if interiorPass{
        floatAt(lightMatrix,1.0/roomSpanX);floatAt(lightMatrix+4,roomSlopeX/roomSpanX);floatAt(lightMatrix+12,-30.0*roomSlopeX/roomSpanX);
        floatAt(lightMatrix+20,-roomSlopeZ/roomSpanZ);floatAt(lightMatrix+24,1.0/roomSpanZ);floatAt(lightMatrix+28,30.0*roomSlopeZ/roomSpanZ);floatAt(lightMatrix+44,2.75);
    }else{
        floatAt(lightMatrix,1.0/39.0);floatAt(lightMatrix+4,0.65/39.0);floatAt(lightMatrix+12,0.0);
        floatAt(lightMatrix+20,0.57/51.0);floatAt(lightMatrix+24,1.0/51.0);floatAt(lightMatrix+28,0.0);floatAt(lightMatrix+44,0.875);
    }
    if !shadowed(){return;}
    if shift{floatAt(lightMatrix+12,-64.0/39.0);floatAt(lightMatrix+28,-23.0/51.0);}
    if !interiorPass && staticDepth!=0{cachedCasters();}
    else{beginLight(lightInfo);if !interiorPass{vkCmdDraw(commands,casterEnd-3,1,3,0);}}
    let first=staticCount+casterSkip;vkCmdDraw(commands,movingEnd-first,1,first+dynamicBase,0);
    vkCmdEndRenderPass(commands);
}
fn freeShadow(){
    closeStaticDepth();
    if lightPipe==0{return;}
    vkDestroyPipeline(device,lightPipe,0);vkDestroyPipelineLayout(device,lightLayout,0);
    vkDestroyBuffer(device,read64(lightingBuffer),0);
    vkDestroyDescriptorPool(device,lightPool,0);vkDestroyDescriptorSetLayout(device,lightSetLayout,0);vkDestroySampler(device,lightSampler,0);
    var k:i64=1;while k<3{
        vkDestroyFramebuffer(device,sunFrame[k],0);vkDestroyImageView(device,read64(sunMap[k]),0);
        vkDestroyImage(device,read64(sunMap[k]+8),0);k+=1;
    }
    vkDestroyFramebuffer(device,lightFrame,0);vkDestroyRenderPass(device,lightPass,0);
    vkDestroyImageView(device,read64(lightDepth),0);vkDestroyImage(device,read64(lightDepth+8),0);lightPipe=0;
}
// Filtered depth comparison at an explicit light-space coordinate.
fn shadowTap(u:i64,v:i64,ref:i64)->i64{
    let uv=fresh();op(5,80);word(51);word(uv);word(u);word(v);
    let sample=fresh();op(8,90);word(3);word(sample);word(56);word(uv);word(ref);word(2);word(lit(0.0));
    return sample;
}
fn loadShadowMaps(){
    op(4,61);word(53);word(56);word(55);
    op(4,61);word(53);word(3163);word(3161);op(4,61);word(53);word(3164);word(3162);
}
fn visibilityAt(x:i64,y:i64,z:i64,nDotL:i64,indoor:i64,demand:i64)->i64{
    if !shadowed(){return lit(1.0);}
    if !earlyTransport{loadShadowMaps();}
    let prune=prunePaneLight && inspectPass!=11;
    let end=fresh();let skip=fresh();
    if prune{pathBranch(above(demand,0.5),end,skip);}
    let shifted=above(component(pushRow(4),0),34.0);
    let localX=subf(x,branchValue(lit(64.0),lit(0.0),shifted));
    let localZ=subf(z,branchValue(lit(23.0),lit(0.0),shifted));
    let heightLocal=branchValue(subf(y,lit(30.0)),y,indoor);
    let u=plus(lit(0.5),mulf(plus(localX,mulf(heightLocal,branchValue(lit(roomSlopeX),lit(0.65),indoor))),branchValue(lit(0.5/roomSpanX),lit(0.5/39.0),indoor)));
    let v=plus(lit(0.5),branchValue(scale(subf(z,scale(heightLocal,roomSlopeZ)),0.5/roomSpanZ),scale(plus(localZ,scale(y,0.57)),0.5/51.0),indoor));
    let bias=mulf(branchValue(lit(0.23),lit(1.0),indoor),plus(lit(1.7/(lightSize as f64)),scale(inv(nDotL),0.0085)));
    let ref=subf(subf(lit(0.875),scale(heightLocal,0.0625)),bias);
    var amount=lit(0.0);var i:i64=0;
    var taps=settings[4]*2;var radius=lit(0.00046);
    if settings[4]>=2{
        // Sample the occluder height distribution at three light-space depths.
        // Comparison filtering keeps the transition continuous across texels.
        let gap=branchValue(lit(0.012),lit(0.048),indoor);
        let near=inv(shadowTap(u,v,subf(ref,scale(gap,0.22))));
        let mid=inv(shadowTap(u,v,subf(ref,gap)));
        let far=inv(shadowTap(u,v,subf(ref,scale(gap,3.0))));
        let extent=lit(0.00055);let test=subf(ref,gap);
        let across=plus(shadowTap(plus(u,extent),v,test),shadowTap(subf(u,extent),v,test));
        let along=plus(shadowTap(u,plus(v,extent),test),shadowTap(u,subf(v,extent),test));
        let border=inv(scale(plus(across,along),0.25));
        let spread=plus(scale(near,0.12),plus(scale(mid,0.16),plus(scale(far,0.24),scale(border,0.48))));
        radius=plus(lit(0.00027),scale(spread,0.00091));
        taps+=2;
    }
    while i<taps{
        let angle=(i as f64)*2.399963;
        let r=sqrt(((i as f64)+0.5)/(taps as f64));
        let a=plus(u,scale(radius,r*cos(angle)));let b=plus(v,scale(radius,r*sin(angle)));
        amount=plus(amount,shadowTap(a,b,ref));i+=1;
    }
    let result=scale(amount,1.0/(taps as f64));
    if prune{return pathMerge(gray(result),gray(lit(1.0)),end,skip).x;}
    return result;
}
