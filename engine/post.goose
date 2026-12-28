var inspectPass:i64=0;
extern fn vkCreateSampler(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkCreateDescriptorSetLayout(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkCreateDescriptorPool(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkAllocateDescriptorSets(a:i64,b:i64,c:i64)->i32;
extern fn vkUpdateDescriptorSets(a:i64,b:i64,c:i64,d:i64,e:i64);
extern fn vkCmdBindDescriptorSets(a:i64,b:i64,c:i64,d:i64,e:i64,f:i64,g:i64,h:i64);
extern fn vkDestroySampler(a:i64,b:i64,c:i64);
extern fn vkDestroyDescriptorSetLayout(a:i64,b:i64,c:i64);
extern fn vkDestroyDescriptorPool(a:i64,b:i64,c:i64);
var hdrTarget:i64=0;
var hdrDepth:i64=0;
var hdrPass:i64=0;
var hdrFrame:i64=0;
var hdrLayout:i64=0;
var hdrPipeline:i64=0;
var basePipe:i64=0;var baseLayout:i64=0;var omitIris:bool=false;
var frameEyes:bool=false;var baseFrames:i64=0;var eyeFrames:i64=0;
fn framePipeline()->i64{
    if basePipe!=0 && !frameEyes{return basePipe;}return hdrPipeline;
}
var overlayStart:i64= -1;var overlayPipe:i64=0;var overlayLayout:i64=0;
var overlayPass:bool=false;var fastOverlay:bool=true;
var vanePipe:i64=0;var vaneLayout:i64=0;var vaneMaterials:bool=false;var vaneVertices:i64=0;
var rigidPipe:i64=0;var rigidLayout:i64=0;var rigidMaterials:bool=false;
var plainPipe:i64=0;var plainLayout:i64=0;var plainMaterials:bool=false;
var prunePaneLight:bool=false;
var pruneKey:bool=true;
var plainVertices:i64=0;
var hdrInfo:i64=0;
var sampler:i64=0;
var setLayout:i64=0;
var setPool:i64=0;
var desc:i64=0;
var pageDepth:i64=0;
var depthOnly:bool=false;var earlyPipe:i64=0;var earlyLayout:i64=0;
var gasEnd:i64=0;var beamEnd:i64=0;
var firePass:bool=false;var firePipeline:i64=0;var fireLayout:i64=0;var fireStart:i64=0;
var volumeSetLayout:i64=0;var volumePool:i64=0;var volumeSet:i64=0;
var heatOptics:bool=false;var heatImage:i64=0;
fn depthSetIndex()->i64{if shadowed(){return 1;}return 0;}
fn prepareVolumeDepth(){
    let sl=record(32);put(sl+20,2);linkAt(sl+24,sl+32);
    put(sl+36,10);put(sl+40,1);put(sl+44,16);
    put(sl+56,1);put(sl+60,1);put(sl+64,1);put(sl+68,16);
    let out=record(0);check(vkCreateDescriptorSetLayout(device,addr(sl),0,addr(out)));volumeSetLayout=read64(out);
    let dp=record(33);put(dp+20,1);put(dp+24,2);linkAt(dp+32,dp+40);put(dp+40,10);put(dp+44,1);
    put(dp+48,1);put(dp+52,1);
    check(vkCreateDescriptorPool(device,addr(dp),0,addr(out)));volumePool=read64(out);
    let ds=record(34);wide(ds+16,volumePool);put(ds+24,1);linkAt(ds+32,ds+40);wide(ds+40,volumeSetLayout);
    volumeSet=record(0);check(vkAllocateDescriptorSets(device,addr(ds),addr(volumeSet)));
    let wr=record(35);wide(wr+16,read64(volumeSet));put(wr+32,1);put(wr+36,10);
    linkAt(wr+40,wr+64);wide(wr+72,read64(hdrDepth));put(wr+80,4);
    vkUpdateDescriptorSets(device,1,addr(wr),0,0);
    put(wr+24,1);put(wr+36,1);wide(wr+64,vaporSampler);wide(wr+72,vaporView);put(wr+80,5);
    vkUpdateDescriptorSets(device,1,addr(wr),0,0);
}
fn preparePost(){
    let prepass=option("GOOSE_PREPASS\0",1)!=0;
    pageDepth=0;if prepass{pageDepth=option("GOOSE_PAGE_DEPTH\0",2);}
    paneOptics=rayMode>=2 && option("GOOSE_PANE_OPTICS\0",1)!=0;
    paneContact=option("GOOSE_PANE_CONTACT\0",1)!=0;reusePaneHit=option("GOOSE_PANE_REUSE\0",1)!=0;
    flushPanes=option("GOOSE_FLUSH_PANES\0",1)!=0;
    prunePaneLight=option("GOOSE_PANE_PRUNE\0",1)!=0;
    pruneKey=option("GOOSE_KEY_DEMAND\0",1)!=0;
    earlyTransport=rayMode>=2 && option("GOOSE_EARLY_PATH\0",1)!=0;
    receiverFilter=option("GOOSE_RECEIVER_FILTER\0",1)!=0;
    depthFootprint=option("GOOSE_DEPTH_FOOTPRINT\0",1)!=0;
    guideFootprint=option("GOOSE_GUIDE_FOOTPRINT\0",1)!=0;
    reuseDepthQuad=option("GOOSE_REUSE_DEPTH_QUAD\0",1)!=0;
    heatOptics=option("GOOSE_HEAT\0",1)!=0;
    heatFootprint=option("GOOSE_HEAT_FOOTPRINT\0",1)!=0;
    reuseColdPixel=option("GOOSE_COLD_REUSE\0",1)!=0;
    axialAA=option("GOOSE_AXIAL_AA\0",1)!=0;
    extendCorners=option("GOOSE_AA_REACH\0",1)!=0;
    post=false;shadowTarget();targets();graphics();
    hdrTarget=colorTarget;hdrDepth=depthTarget;hdrPass=renderPass;hdrFrame=framebuffer;
    hdrLayout=layoutHandle;hdrPipeline=pipeline;
    baseFrames=0;eyeFrames=0;
    if continuousEyes && option("GOOSE_EYE_PIPE\0",1)!=0{
        omitIris=true;graphics();basePipe=pipeline;baseLayout=layoutHandle;omitIris=false;
    }
    fastOverlay=option("GOOSE_FAST_OVERLAY\0",1)!=0 && (inspectPass==0 || inspectPass==10);
    if fastOverlay{
        overlayPass=true;graphics();overlayPipe=pipeline;overlayLayout=layoutHandle;overlayPass=false;
    }
    if shadowed() && option("GOOSE_AREA_LIGHT\0",1)!=0{
        areaPass=true;graphics();areaPipe=pipeline;areaLayout=layoutHandle;areaPass=false;
    }
    if rayMode>=2 && option("GOOSE_MATERIAL_BATCHES\0",1)!=0{
        let sheets=paneOptics;paneOptics=false;
        plainMaterials=true;graphics();plainPipe=pipeline;plainLayout=layoutHandle;plainMaterials=false;
        if indirect && option("GOOSE_RIGID_STATIC\0",1)!=0{
            plainMaterials=true;rigidMaterials=true;graphics();rigidPipe=pipeline;rigidLayout=layoutHandle;
            rigidMaterials=false;plainMaterials=false;
        }
        if option("GOOSE_VANE_BATCHES\0",1)!=0{
            plainMaterials=true;vaneMaterials=true;graphics();vanePipe=pipeline;vaneLayout=layoutHandle;
            vaneMaterials=false;plainMaterials=false;
        }
        if areaPipe!=0{
            areaPass=true;plainMaterials=true;graphics();areaPlain=pipeline;areaPlainLayout=layoutHandle;
            if vanePipe!=0{vaneMaterials=true;graphics();areaVane=pipeline;areaVaneLayout=layoutHandle;vaneMaterials=false;}
            areaPass=false;plainMaterials=false;
        }
        paneOptics=sheets;
    }
    if prepass{
        depthOnly=true;graphics();earlyPipe=pipeline;earlyLayout=layoutHandle;depthOnly=false;
    }
    preparePyramid();
    prepareWaveIndices();liquidPass=true;graphics();waterLayout=layoutHandle;waterPipe=pipeline;
    runoffPass=true;graphics();runoffLayout=layoutHandle;runoffPipe=pipeline;
    fullRunoff=true;graphics();fullLayout=layoutHandle;fullPipe=pipeline;
    fullRunoff=false;runoffPass=false;liquidPass=false;
    prefillWater=option("GOOSE_WATER_PREPASS\0",1)!=0;
    prepareVolumeDepth();
    firePass=true;graphics();fireLayout=layoutHandle;firePipeline=pipeline;firePass=false;
    let out=record(0);
    let s=record(31);
    floatAt(s+68,(levels-1) as f64);
    put(s+20,1);put(s+24,1);put(s+32,2);put(s+36,2);put(s+40,2);
    check(vkCreateSampler(device,addr(s),0,addr(out)));sampler=read64(out);
    let sl=record(32);put(sl+20,1);linkAt(sl+24,sl+32);
    put(sl+36,1);put(sl+40,1);put(sl+44,16);
    if rayMode>=2{put(sl+20,2);put(sl+56,1);put(sl+60,1);put(sl+64,1);put(sl+68,16);}
    if heatOptics{
        let count=get(sl+20);let entry=sl+32+24*count;
        put(sl+20,count+1);put(entry,2);put(entry+4,1);put(entry+8,1);put(entry+12,16);
    }
    check(vkCreateDescriptorSetLayout(device,addr(sl),0,addr(out)));setLayout=read64(out);
    let dp=record(33);put(dp+20,1);put(dp+24,1);linkAt(dp+32,dp+40);put(dp+40,1);put(dp+44,1);
    put(dp+44,get(sl+20));
    check(vkCreateDescriptorPool(device,addr(dp),0,addr(out)));setPool=read64(out);
    let ds=record(34);wide(ds+16,setPool);put(ds+24,1);linkAt(ds+32,ds+40);wide(ds+40,setLayout);
    desc=record(0);check(vkAllocateDescriptorSets(device,addr(ds),addr(desc)));
    let wr=record(35);wide(wr+16,read64(desc));put(wr+32,1);put(wr+36,1);
    linkAt(wr+40,wr+64);wide(wr+64,sampler);wide(wr+72,radiance);put(wr+80,5);
    vkUpdateDescriptorSets(device,1,addr(wr),0,0);
    if rayMode>=2{put(wr+24,1);wide(wr+72,read64(indirectImage));vkUpdateDescriptorSets(device,1,addr(wr),0,0);}
    if heatOptics{put(wr+24,2);wide(wr+72,read64(heatImage));vkUpdateDescriptorSets(device,1,addr(wr),0,0);}
    post=true;targets();graphics();
}
fn releasePost(){
    if basePipe!=0{vkDestroyPipeline(device,basePipe,0);vkDestroyPipelineLayout(device,baseLayout,0);basePipe=0;}
    if rigidPipe!=0{vkDestroyPipeline(device,rigidPipe,0);vkDestroyPipelineLayout(device,rigidLayout,0);rigidPipe=0;}
    if overlayPipe!=0{vkDestroyPipeline(device,overlayPipe,0);vkDestroyPipelineLayout(device,overlayLayout,0);overlayPipe=0;}
    if areaVane!=0{vkDestroyPipeline(device,areaVane,0);vkDestroyPipelineLayout(device,areaVaneLayout,0);areaVane=0;}
    if areaPlain!=0{vkDestroyPipeline(device,areaPlain,0);vkDestroyPipelineLayout(device,areaPlainLayout,0);areaPlain=0;}
    if areaPipe!=0{vkDestroyPipeline(device,areaPipe,0);vkDestroyPipelineLayout(device,areaLayout,0);areaPipe=0;}
    if vanePipe!=0{vkDestroyPipeline(device,vanePipe,0);vkDestroyPipelineLayout(device,vaneLayout,0);vanePipe=0;}
    if plainPipe!=0{vkDestroyPipeline(device,plainPipe,0);vkDestroyPipelineLayout(device,plainLayout,0);plainPipe=0;}
    if earlyPipe!=0{vkDestroyPipeline(device,earlyPipe,0);vkDestroyPipelineLayout(device,earlyLayout,0);earlyPipe=0;}
    vkDestroyBuffer(device,read64(surfaceIndices),0);
    vkDestroyPipeline(device,fullPipe,0);vkDestroyPipelineLayout(device,fullLayout,0);
    vkDestroyPipeline(device,runoffPipe,0);vkDestroyPipelineLayout(device,runoffLayout,0);
    vkDestroyPipeline(device,waterPipe,0);vkDestroyPipelineLayout(device,waterLayout,0);
    vkDestroyPipeline(device,firePipeline,0);vkDestroyPipelineLayout(device,fireLayout,0);
    vkDestroyDescriptorPool(device,volumePool,0);vkDestroyDescriptorSetLayout(device,volumeSetLayout,0);
    vkDestroySampler(device,vaporSampler,0);vkDestroyImageView(device,vaporView,0);
    vkDestroyImage(device,vaporImage,0);vkDestroyBuffer(device,read64(vaporUpload),0);
    vkDestroyPipeline(device,hdrPipeline,0);vkDestroyPipelineLayout(device,hdrLayout,0);
    freeShadow();
    vkDestroyDescriptorPool(device,setPool,0);vkDestroyDescriptorSetLayout(device,setLayout,0);vkDestroySampler(device,sampler,0);
    vkDestroyFramebuffer(device,hdrFrame,0);vkDestroyRenderPass(device,hdrPass,0);
    vkDestroyImageView(device,radiance,0);
    if heatOptics{vkDestroyImageView(device,read64(heatImage),0);vkDestroyImage(device,read64(heatImage+8),0);}
    if rayMode>=2{vkDestroyImageView(device,read64(indirectImage),0);vkDestroyImage(device,read64(indirectImage+8),0);}
    vkDestroyImageView(device,read64(hdrTarget),0);vkDestroyImageView(device,read64(hdrDepth),0);
    vkDestroyImage(device,read64(hdrTarget+8),0);vkDestroyImage(device,read64(hdrDepth+8),0);
}
fn renderWorld(){
    selectPages();
    vkCmdBeginRenderPass(commands,addr(hdrInfo),0);
    if earlyPipe!=0{
        vkCmdBindPipeline(commands,0,earlyPipe);
        vkCmdPushConstants(commands,earlyLayout,17,0,128,addr(matrix));
        bindSceneVertices();
        if prefillWater && shoreStart>runoffStart{vkCmdDraw(commands,shoreStart-runoffStart,1,runoffStart+dynamicBase,0);}
        drawPosed(staticCount,waterStart,false,false);
        staticDraw();
        if pageDepth>0{renderPages();}
    }
    if stampCount>8{stageMark(8);}
    if frameEyes{eyeFrames+=1;}else if basePipe!=0 && !(areaActive && areaPipe!=0){baseFrames+=1;}
    let area=areaActive && areaPipe!=0;
    if area{vkCmdBindPipeline(commands,0,areaPipe);}else{vkCmdBindPipeline(commands,0,framePipeline());}
    if shadowed(){vkCmdBindDescriptorSets(commands,0,hdrLayout,0,1,addr(lightSet),0,0);}
    if rayMode!=0{vkCmdBindDescriptorSets(commands,0,hdrLayout,traceSetIndex(),1,addr(raySet),0,0);}
    vkCmdPushConstants(commands,hdrLayout,17,0,128,addr(matrix));
    bindSceneVertices();
    var opaqueEnd=waterStart;
    if overlayPipe!=0 && overlayStart>=staticCount && overlayStart<waterStart{opaqueEnd=overlayStart;}
    drawPosed(staticCount,opaqueEnd,false,plainPipe!=0);
    if opaqueEnd<waterStart{
        vkCmdBindPipeline(commands,0,overlayPipe);
        vkCmdDraw(commands,waterStart-opaqueEnd,1,opaqueEnd+dynamicBase,0);
        if area{vkCmdBindPipeline(commands,0,areaPipe);}else{vkCmdBindPipeline(commands,0,framePipeline());}
    }
    if stampCount>8{stageMark(9);}
    if area{staticDraw();}else{drawStaticMaterials();}
    renderPages();
    if stampCount>8{stageMark(10);}
    if fireStart>waterStart{
        vkCmdBindPipeline(commands,0,waterPipe);
        if surfaceCount>0{
            vkCmdBindIndexBuffer(commands,read64(surfaceIndices),0,1);
            vkCmdDrawIndexed(commands,30720,1,0,(waterStart+dynamicBase) as i32,0);
        }
        if shoreStart>runoffStart{
            vkCmdBindPipeline(commands,0,fullPipe);
            vkCmdDraw(commands,shoreStart-runoffStart,1,runoffStart+dynamicBase,0);
        }
        if runoffEnd>shoreStart{
            vkCmdBindPipeline(commands,0,runoffPipe);
            vkCmdDraw(commands,runoffEnd-shoreStart,1,shoreStart+dynamicBase,0);
        }
        if fireStart>runoffEnd{
            vkCmdBindPipeline(commands,0,waterPipe);
            vkCmdDraw(commands,fireStart-runoffEnd,1,runoffEnd+dynamicBase,0);
        }
    }
    if stampCount>8{stageMark(11);}
    vkCmdNextSubpass(commands,0);
    vkCmdBindPipeline(commands,0,firePipeline);
    vkCmdBindDescriptorSets(commands,0,fireLayout,depthSetIndex(),1,addr(volumeSet),0,0);
    if shadowed(){vkCmdBindDescriptorSets(commands,0,fireLayout,0,1,addr(lightSet),0,0);}
    let visible=inspectPass!=2 && inspectPass!=11 && inspectPass!=9 && inspectPass!=12 && inspectPass!=13 && inspectPass!=21 && inspectPass!=22 && inspectPass!=23;
    if effectBase!=0{
        stageMark(effectBase);
        if visible && gasEnd>fireStart{vkCmdDraw(commands,gasEnd-fireStart,1,fireStart+dynamicBase,0);}
        stageMark(effectBase+1);
        if visible && beamEnd>gasEnd{vkCmdDraw(commands,beamEnd-gasEnd,1,gasEnd+dynamicBase,0);}
        stageMark(effectBase+2);
        if visible && countV>beamEnd{vkCmdDraw(commands,countV-beamEnd,1,beamEnd+dynamicBase,0);}
        stageMark(effectBase+3);
    }else if visible{vkCmdDraw(commands,countV-fireStart,1,fireStart+dynamicBase,0);}
    vkCmdEndRenderPass(commands);
}
fn fetch(u:i64,v:i64)->i64{return levelAt(u,v,0);}
fn levelAt(u:i64,v:i64,lod:i64)->i64{
    let uv=fresh();op(5,80);word(51);word(uv);word(u);word(v);
    let id=fresh();op(7,88);word(4);word(id);word(56);word(uv);word(2);word(lit(lod as f64));return id;
}
// Camera response at f/4, 1/60 second, ISO 800. Scene luminance is in
// units of 144 cd/m2. One compensation stop doubles linear exposure.
fn exposureScale()->f64{
    var compensation:f64=1.0;
    if settings[15]==1{compensation=0.25;}if settings[15]==2{compensation=0.5;}
    if settings[15]==3{compensation=2.0;}if settings[15]==4{compensation=4.0;}
    let evFactor=4.0*4.0*60.0*100.0/800.0;
    return compensation*144.0/(1.2*evFactor);
}
fn heatAt(u:i64,v:i64)->i64{
    let uv=fresh();op(5,80);word(51);word(uv);word(u);word(v);
    let id=fresh();op(7,88);word(4);word(id);word(3193);word(uv);word(2);word(lit(0.0));
    return component(id,0);
}
var heatFootprint:bool=true;var reuseColdPixel:bool=true;
fn limitHeat(u:i64,v:i64,depth:i64,du:i64,dv:i64,column:i64)->Ray{
    let target=component(fetch(plus(u,du),plus(v,dv)),3);
    let edge=ext(4,subf(depth,target));
    let threshold=plus(lit(0.002),scale(depth,0.028));
    let weight=inv(ease(sat(divf(edge,threshold))));
    let sx=mulf(du,weight);let sy=mulf(dv,weight);
    if !heatFootprint{return Ray{x:sx,y:sy,z:column};}
    // Test the footprint at the final displacement. A tiny contribution
    // from a different layer can disappear in the interpolated distance.
    let quad=depthQuad(plus(u,sx),plus(v,sy));
    var gap=lit(0.0);var i:i64=0;
    while i<4{
        gap=ext2(40,gap,ext(4,subf(depth,component(quad,i))));i+=1;
    }
    let reject=above(subf(gap,threshold),0.0);
    return Ray{x:branchValue(lit(0.0),sx,reject),y:branchValue(lit(0.0),sy,reject),z:column};
}
fn heatOffset(u:i64,v:i64,depth:i64)->Ray{
    op(4,61);word(53);word(3193);word(3192);
    let column=heatAt(u,v);let end=fresh();let cold=fresh();
    pathBranch(above(mulf(column,sat(scale(depth,4.0))),0.00001),end,cold);
    let aspect=(height as f64)/(width as f64);
    let dx=lit(0.0016*aspect);let dy=lit(0.0016);
    let gx=subf(heatAt(subf(u,dx),v),heatAt(plus(u,dx),v));
    let gy=subf(heatAt(u,subf(v,dy)),heatAt(u,plus(v,dy)));
    let strength=mulf(ease(sat(scale(column,92.0))),ext(32,plus(lit(0.0016),plus(sq(gx),sq(gy)))));
    let du=scale(mulf(gx,strength),0.0015*aspect);let dv=scale(mulf(gy,strength),0.0015);
    return pathMerge(limitHeat(u,v,depth,du,dv,column),gray(lit(0.0)),end,cold);
}
fn displacedColor(orig:i64,u:i64,v:i64)->i64{
    if !reuseColdPixel{return fetch(u,v);}
    let delta=plus(ext(4,subf(u,component(22,0))),ext(4,subf(v,component(22,1))));
    let done=fresh();let cold=fresh();let moved=fresh();
    let active=above(delta,0.0);op(3,247);word(done);word(0);op(4,250);word(active);word(moved);word(cold);
    op(2,248);word(moved);let sample=fetch(u,v);op(2,249);word(done);
    op(2,248);word(cold);op(2,249);word(done);op(2,248);word(done);
    return mergeRGB(sample,orig,moved,cold);
}
var axialAA:bool=true;
var extendCorners:bool=true;
fn peakDelta(d:Ray)->i64{
    return ext2(40,ext(4,d.x),ext2(40,ext(4,d.y),ext(4,d.z)));
}
// Preserve the hue of a contrast step. Bound the influence of a single
// HDR outlier and ignore taps belonging to the zero-depth overlay.
fn neighborDelta(base:Ray,x:i64,y:i64)->Ray{
    let tap=fetch(x,y);
    let d=diff3(unpackRay(tap),base);
    let gain=divf(lit(1.0),ext2(40,lit(1.0),peakDelta(d)));
    return times3(d,branchValue(gain,lit(0.0),above(ext(4,component(tap,3)),0.0001)));
}
fn resolveAxial(base:Ray,u:i64,v:i64,px:i64,py:i64)->Ray{
    let left=neighborDelta(base,subf(u,px),v);let right=neighborDelta(base,plus(u,px),v);
    let up=neighborDelta(base,u,subf(v,py));let down=neighborDelta(base,u,plus(v,py));
    let x=sum3(left,right);let y=sum3(up,down);
    // A straight horizontal or vertical feature has zero curvature along
    // its tangent. At staircase corners both second differences contribute.
    let bend=ext2(37,peakDelta(x),peakDelta(y));
    // At an edge corner, the diagonal between the two contrasting
    // neighbours continues the opposite surface. A thin line ends sooner.
    let dx=subf(peakDelta(right),peakDelta(left));let dy=subf(peakDelta(down),peakDelta(up));
    let sx=plus(u,mulf(ext(6,dx),px));let sy=plus(v,mulf(ext(6,dy),py));
    let across=peakDelta(neighborDelta(base,sx,sy));
    let corner=sat(ext2(37,across,ext2(37,ext(4,dx),ext(4,dy))));
    let rate=plus(lit(0.25*(0.18-0.02*(settings[7] as f64))),scale(corner,0.12));
    let k=mulf(sat(scale(bend,2.4)),rate);
    let resolved=sum3(base,times3(sum3(x,y),k));
    if !extendCorners{return resolved;}
    // On a one-sided step, look two pixels along the tangent. Only
    // extend coverage if a single end continues the same color change.
    let vertical=above(subf(ext(4,dx),ext(4,dy)),0.0);
    let strong=ext2(40,ext(4,dx),ext(4,dy));
    let strength=sat(scale(subf(strong,lit(0.13)),3.0));
    let reach=mulf(strength,inv(sat(scale(bend,5.0))));
    let end=fresh();let skip=fresh();pathBranch(above(reach,0.0),end,skip);
    let tx=branchValue(lit(0.0),scale(px,2.0),vertical);
    let ty=branchValue(scale(py,2.0),lit(0.0),vertical);
    let a=neighborDelta(base,subf(u,tx),subf(v,ty));
    let b=neighborDelta(base,plus(u,tx),plus(v,ty));
    let da=peakDelta(a);let db=peakDelta(b);
    let farDelta=chooseRay(above(subf(da,db),0.0),a,b);
    let acrossDelta=chooseRay(vertical,x,y);
    let agreement=inv(sat(scale(peakDelta(diff3(farDelta,acrossDelta)),3.0)));
    // A two-pixel step can end on both sides of this pixel. Require
    // the opposite material to continue one row away from the turn.
    let away=ext(6,subf(da,db));
    let nx=branchValue(ext(6,dx),away,vertical);
    let ny=branchValue(away,ext(6,dy),vertical);
    let follow=neighborDelta(base,plus(u,mulf(nx,px)),plus(v,mulf(ny,py)));
    let continues=inv(sat(scale(peakDelta(diff3(follow,acrossDelta)),3.0)));
    let weight=mulf(mulf(reach,mulf(continues,agreement)),sat(scale(ext(4,subf(da,db)),2.0)));
    return pathMerge(sum3(resolved,times3(farDelta,scale(weight,0.125))),resolved,end,skip);
}
fn postColor()->i64{
    op(4,61);word(53);word(56);word(55);
    var u=component(22,0);var v=component(22,1);
    if inspectPass==21 || inspectPass==23{return packRay(unpackRay(fetch(u,v)));}
    if inspectPass==20 && rayMode>=2{
        // Inspect the same RGB attachment for both opaque and liquid hits.
        op(4,61);word(53);word(3102);word(3101);
        return packRay(unpackRay(indirectAt(u,v)));
    }
    let param=pushRow(4);let time=component(param,3);
    let px=lit(1.0/(width as f64));let py=lit(1.0/(height as f64));
    let orig=fetch(u,v);let depth=ext(4,component(orig,3));
    if inspectPass==24{
        let shift=limitHeat(u,v,depth,scale(px,0.03125),lit(0.0),lit(1.0));
        return packRay(unpackRay(displacedColor(orig,plus(u,shift.x),plus(v,shift.y))));
    }
    // Screen-space floor reflections require derivatives from the whole quad,
    // including lanes on the other side of a menu or HUD boundary.
    if fastOverlay && (rayMode>=2 || settings[5]==0){
        // Zero-distance samples bypass the camera response but still fade.
        let scene=fresh();let flat=fresh();let test=above(depth,0.0001);
        op(3,247);word(scene);word(0);op(4,250);word(test);word(scene);word(flat);
        op(2,248);word(flat);
        let overlayFade=inv(sat(component(pushRow(7),3)));
        save4(13,packRay(times3(unpackRay(orig),overlayFade)));
        op(1,253);op(2,248);word(scene);
    }
    if heatOptics && (inspectPass==0 || inspectPass==5 || inspectPass==10){
        // Negative distance tags the existing lava distortion. Preserve its
        // boundary and reuse its color lookup for the gas displacement.
        let shift=heatOffset(u,v,component(orig,3));
        u=plus(u,shift.x);v=plus(v,shift.y);
    }
    let fade=inv(sat(component(pushRow(7),3)));
    var denoised=gray(lit(0.0));if rayMode>=2{denoised=filterTransport(u,v,depth,px,py);}
    if inspectPass==19 || inspectPass==22{return vector(denoised.x,denoised.y,denoised.z,lit(1.0));}
    let heat=scale(sat(scale(component(orig,3),-1.0)),0.85);
    let warp=mulf(mulf(px,heat),ext(13,plus(plus(scale(v,194.0),scale(time,6.0)),ext(13,scale(u,76.0)))));
    let warped=displacedColor(orig,plus(u,warp),v);
    let inside=above(ext2(40,component(orig,3),scale(component(warped,3),-1.0)),0.0);
    var bloom:i64[3];var smooth:i64[3];var c:i64=0;
    while c<3{bloom[c]=lit(0.0);smooth[c]=lit(0.0);c+=1;}
    var occlusion=lit(0.0);
    var i:i64=1;
    while i<levels{
        let sample=levelAt(u,v,i);
        c=0;while c<3{
            let energy=ext2(40,lit(0.0),subf(component(sample,c),lit(0.49)));
            bloom[c]=plus(bloom[c],scale(energy,0.023+0.009*(i as f64)));c+=1;
        }
        i+=1;
    }
    let taps=4+settings[4]*2;
    i=0;while i<taps && settings[4]>0{
        let a=(i as f64)*2.399963;let radius=1.5+(i as f64)*0.87;
        let sample=fetch(plus(u,scale(px,radius*cos(a))),plus(v,scale(py,radius*sin(a))));
        let delta=subf(depth,ext(4,component(sample,3)));
        occlusion=plus(occlusion,mulf(sat(scale(subf(delta,lit(0.04)),4.0)),sat(inv(scale(delta,0.64)))));i+=1;
    }
    let ao=inv(scale(occlusion,0.74/(taps as f64)));
    let vignette=inv(scale(plus(sq(subf(u,lit(0.5))),sq(subf(v,lit(0.5)))),1.02));
    let direct=chooseRay(inside,unpackRay(warped),unpackRay(orig));
    var resolved=direct;
    if settings[7]>0 && axialAA{resolved=resolveAxial(direct,u,v,px,py);}
    if settings[7]>0 && !axialAA{
        i=0;
        while i<4{
            let a=(i as f64)*1.570796327+0.7854;
            let sample=fetch(plus(u,scale(px,cos(a))),plus(v,scale(py,sin(a))));
            c=0;while c<3{smooth[c]=plus(smooth[c],scale(component(sample,c),0.25));c+=1;}
            i+=1;
        }
    }
    var reflection=orig;
    if settings[5]>0 && rayMode<2{reflection=floorTrace(u,v,depth,param);}
    let ui=above(depth,0.0001);
    let immersed=above(scale(component(pushRow(7),3),-1.0),0.5);
    c=0;
    while c<3{
        let base=rayChannel(direct,c);var light=rayChannel(resolved,c);
        if settings[7]>0 && !axialAA{
            let contrast=sat(scale(ext(4,subf(light,smooth[c])),2.4));
            light=blend(light,smooth[c],scale(contrast,0.28-0.032*(settings[7] as f64)));
        }
        if inspectPass==25{smooth[c]=light;c+=1;continue;}
        if settings[5]>0 && rayMode<2 && inspectPass!=7{light=plus(light,scale(mulf(component(reflection,c),component(reflection,3)),0.19));}
        if rayMode>=2{var bounce=denoised.x;if c==1{bounce=denoised.y;}if c==2{bounce=denoised.z;}light=plus(light,bounce);if inspectPass==14{light=bounce;}}
        let inWater=medium(gray(light),depth);var wet=inWater.x;if c==1{wet=inWater.y;}if c==2{wet=inWater.z;}
        light=branchValue(wet,light,immersed);
        let hdr=scale(mulf(vignette,plus(mulf(light,ao),bloom[c])),exposureScale());
        let aces=divf(mulf(hdr,plus(scale(hdr,2.51),lit(0.03))),plus(mulf(hdr,plus(scale(hdr,2.43),lit(0.59))),lit(0.14)));
        smooth[c]=mulf(fade,branchValue(ext(31,sat(aces)),component(orig,c),ui));
        if inspectPass==1 || inspectPass==2 {smooth[c]=ext(31,sat(component(orig,c)));}
        if inspectPass==3 {smooth[c]=sat(scale(depth,0.067));}
        if inspectPass==4 {smooth[c]=ext(31,sat(bloom[c]));}
        if inspectPass==5 {smooth[c]=sat(scale(ext(4,subf(base,component(orig,c))),2.0));}
        if inspectPass==6 {smooth[c]=ao;}
        if inspectPass==7 {smooth[c]=sat(scale(ext(4,subf(light,base)),2.0));}
        if inspectPass==8 {smooth[c]=sat(mulf(component(reflection,c),component(reflection,3)));}
        c+=1;
    }
    return vector(smooth[0],smooth[1],smooth[2],lit(1.0));
}
// Planar screen-space trace. Unproject the HDR distance, reflect across the
// ground normal, then accept the first close depth crossing in camera space.
fn floorTrace(u:i64,v:i64,d:i64,param:i64)->i64{
    let cameraData=pushRow(7);let cp=component(cameraData,0);let sp=component(cameraData,1);
    let forward=scale(subf(lit(0.5),v),2.0/1.48);
    let side=scale(subf(u,lit(0.5)),2.0*(width as f64)/(1.48*(height as f64)));
    let invLength=ext(32,plus(lit(1.0),plus(sq(side),sq(forward))));
    let dy=plus(mulf(cp,forward),sp);
    let plane=plus(component(param,1),mulf(mulf(d,invLength),dy));
    // Horizontal receivers at arbitrary elevations, facing the viewer.
    let gradient=plus(ext(4,deriv(plane,207)),ext(4,deriv(plane,208)));
    let facing=sat(scale(subf(component(param,1),plane),3.0));
    let planar=inv(sat(scale(subf(gradient,plus(lit(0.001),scale(d,0.00062))),110.0)));
    let visible=mulf(mulf(planar,facing),sat(scale(subf(d,lit(1.0)),0.47)));
    let skip=above(visible,0.01);
    let yes=fresh();let no=fresh();let end=fresh();
    op(3,247);word(end);word(0);op(4,250);word(skip);word(yes);word(no);
    op(2,248);word(yes);
    var found=lit(0.0);var rgb:i64[3];
    var c:i64=0;while c<3{rgb[c]=lit(0.0);c+=1;}
    var i:i64=1;let steps=2+settings[5]*3;
    while i<=steps{
        let r=(i as f64)/(steps as f64);
        let step=lit(0.14+10.0*r*r);
        let z=plus(d,step);
        let offset=scale(mulf(dy,step),2.0);
        let depth=ext2(40,lit(0.075),subf(z,mulf(sp,offset)));
        let sy=subf(lit(0.5),scale(divf(subf(mulf(forward,z),mulf(cp,offset)),depth),0.74));
        let sx=plus(lit(0.5),mulf(subf(u,lit(0.5)),divf(z,depth)));
        // Point sample distance and radiance together. Bilinear interpolation
        // across a step creates a fictitious surface at the depth edge.
        let ux=scale(plus(ext(8,scale(sx,width as f64)),lit(0.5)),1.0/(width as f64));
        let uy=scale(plus(ext(8,scale(sy,height as f64)),lit(0.5)),1.0/(height as f64));
        let uv=fresh();op(5,80);word(51);word(uv);word(ux);word(uy);
        let sample=fresh();op(7,88);word(4);word(sample);word(56);word(uv);word(2);word(lit(0.0));
        let target=ext(4,component(sample,3));
        let delta=ext(4,subf(ext(31,subf(sq(z),scale(mulf(mulf(d,step),sq(mulf(dy,invLength))),4.0))),target));
        let margin=ext2(37,ext2(37,sat(sx),sat(inv(sx))),ext2(37,sat(sy),sat(inv(sy))));
        let confidence=mulf(sat(scale(margin,17.0)),sat(inv(scale(delta,1.0/(0.36+r*1.15)))));
        let offX=scale(subf(ux,lit(0.5)),2.0*(width as f64)/(1.48*(height as f64)));
        let offY=scale(subf(lit(0.5),uy),2.0/1.48);
        let invRay=ext(32,plus(lit(1.0),plus(sq(offX),sq(offY))));
        let worldY=plus(component(param,1),mulf(target,mulf(invRay,plus(mulf(cp,offY),sp))));
        let valid=sat(scale(subf(subf(worldY,plane),lit(0.014)),19.0));
        let weight=mulf(valid,mulf(inv(found),mulf(confidence,sat(scale(subf(target,d),1.6)))));
        c=0;while c<3{
            rgb[c]=plus(rgb[c],mulf(weight,ext2(37,component(sample,c),lit(2.4))));c+=1;
        }
        found=plus(found,weight);
        i+=1;
    }
    let result=vector(rgb[0],rgb[1],rgb[2],visible);
    op(2,249);word(end);op(2,248);word(no);
    let zero=vector(lit(0.0),lit(0.0),lit(0.0),lit(0.0));
    op(2,249);word(end);op(2,248);word(end);
    let out=fresh();op(7,245);word(4);word(out);word(result);word(yes);word(zero);word(no);
    return out;
}
