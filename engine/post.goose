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
var hdrInfo:i64=0;
var sampler:i64=0;
var setLayout:i64=0;
var setPool:i64=0;
var desc:i64=0;
var firePass:bool=false;var firePipeline:i64=0;var fireLayout:i64=0;var fireStart:i64=0;
fn preparePost(){
    post=false;targets();graphics();
    hdrTarget=colorTarget;hdrDepth=depthTarget;hdrPass=renderPass;hdrFrame=framebuffer;
    hdrLayout=layoutHandle;hdrPipeline=pipeline;
    firePass=true;graphics();fireLayout=layoutHandle;firePipeline=pipeline;firePass=false;
    let out=record(0);
    let s=record(31);
    put(s+20,1);put(s+24,1);put(s+32,2);put(s+36,2);put(s+40,2);
    check(vkCreateSampler(device,addr(s),0,addr(out)));sampler=read64(out);
    let sl=record(32);put(sl+20,1);linkAt(sl+24,sl+32);
    put(sl+36,1);put(sl+40,1);put(sl+44,16);
    check(vkCreateDescriptorSetLayout(device,addr(sl),0,addr(out)));setLayout=read64(out);
    let dp=record(33);put(dp+20,1);put(dp+24,1);linkAt(dp+32,dp+40);put(dp+40,1);put(dp+44,1);
    check(vkCreateDescriptorPool(device,addr(dp),0,addr(out)));setPool=read64(out);
    let ds=record(34);wide(ds+16,setPool);put(ds+24,1);linkAt(ds+32,ds+40);wide(ds+40,setLayout);
    desc=record(0);check(vkAllocateDescriptorSets(device,addr(ds),addr(desc)));
    let wr=record(35);wide(wr+16,read64(desc));put(wr+32,1);put(wr+36,1);
    linkAt(wr+40,wr+64);wide(wr+64,sampler);wide(wr+72,read64(hdrTarget));put(wr+80,5);
    vkUpdateDescriptorSets(device,1,addr(wr),0,0);
    post=true;targets();graphics();
}
fn releasePost(){
    vkDestroyPipeline(device,firePipeline,0);vkDestroyPipelineLayout(device,fireLayout,0);
    vkDestroyPipeline(device,hdrPipeline,0);vkDestroyPipelineLayout(device,hdrLayout,0);
    vkDestroyDescriptorPool(device,setPool,0);vkDestroyDescriptorSetLayout(device,setLayout,0);vkDestroySampler(device,sampler,0);
    vkDestroyFramebuffer(device,hdrFrame,0);vkDestroyRenderPass(device,hdrPass,0);
    vkDestroyImageView(device,read64(hdrTarget),0);vkDestroyImageView(device,read64(hdrDepth),0);
    vkDestroyImage(device,read64(hdrTarget+8),0);vkDestroyImage(device,read64(hdrDepth+8),0);
}
fn renderWorld(){
    vkCmdBeginRenderPass(commands,addr(hdrInfo),0);
    vkCmdBindPipeline(commands,0,hdrPipeline);
    vkCmdPushConstants(commands,hdrLayout,17,0,128,addr(matrix));
    vkCmdBindVertexBuffers(commands,0,1,addr(vertices),addr(vertices+8));
    vkCmdDraw(commands,fireStart-staticCount,1,staticCount+dynamicBase,0);
    vkCmdDraw(commands,staticCount-3,1,3,0);
    vkCmdBindPipeline(commands,0,firePipeline);
    vkCmdDraw(commands,countV-fireStart,1,fireStart+dynamicBase,0);
    vkCmdEndRenderPass(commands);
}
fn fetch(u:i64,v:i64)->i64{
    let uv=fresh();op(5,80);word(51);word(uv);word(u);word(v);
    let id=fresh();op(5,87);word(4);word(id);word(56);word(uv);return id;
}
fn postColor()->i64{
    op(4,61);word(53);word(56);word(55);
    let u=component(22,0);let v=component(22,1);
    let param=pushRow(4);let time=component(param,3);
    let px=lit(1.0/(width as f64));let py=lit(1.0/(height as f64));
    let orig=fetch(u,v);let depth=component(orig,3);
    let hotPixel=sat(subf(component(orig,0),lit(1.5)));
    let rising=sat(subf(component(fetch(u,plus(v,lit(0.022))),0),lit(1.32)));
    let heat=scale(mulf(sat(depth),plus(hotPixel,rising)),0.0019);
    let warp=mulf(heat,ext(13,plus(plus(scale(v,194.0),scale(time,6.0)),ext(13,scale(u,76.0)))));
    let center=fetch(plus(u,warp),v);
    var bloom:i64[3];var smooth:i64[3];var c:i64=0;
    while c<3{bloom[c]=lit(0.0);smooth[c]=lit(0.0);c+=1;}
    var occlusion=lit(0.0);
    var taps:i64=8;
    if settings[3]==0{taps=4;}
    if settings[3]==3{taps=16;}
    var i:i64=0;
    while i<taps{
        let a=(i as f64)*2.399963;
        let r=0.003+0.031*(((i*5)%taps) as f64)/(taps as f64);
        let sample=fetch(plus(u,lit(r*cos(a)*0.5625)),plus(v,lit(r*sin(a))));
        let delta=subf(depth,component(sample,3));
        if settings[4]>0{
            occlusion=plus(occlusion,mulf(sat(scale(subf(delta,lit(0.04)),4.0)),sat(inv(scale(delta,0.64)))));
        }
        c=0;
        while c<3{
            let value=component(sample,c);
            bloom[c]=plus(bloom[c],ext2(40,lit(0.0),subf(value,lit(1.0))));
            c+=1;
        }
        i+=1;
    }
    let ao=inv(scale(occlusion,1.35/(taps as f64)));
    let vignette=inv(scale(plus(sq(subf(u,lit(0.5))),sq(subf(v,lit(0.5)))),1.02));
    if settings[7]>0{
        i=0;
        while i<4{
            let a=(i as f64)*1.570796327+0.7854;
            let sample=fetch(plus(u,scale(px,cos(a))),plus(v,scale(py,sin(a))));
            c=0;while c<3{smooth[c]=plus(smooth[c],scale(component(sample,c),0.25));c+=1;}
            i+=1;
        }
    }
    var reflection=orig;
    if settings[5]>0{reflection=floorTrace(u,v,depth,param);}
    let ui=above(depth,0.0001);
    c=0;
    while c<3{
        var light=component(center,c);
        if settings[7]>0{
            let contrast=sat(scale(ext(4,subf(light,smooth[c])),2.4));
            light=blend(light,smooth[c],scale(contrast,0.33+0.1*(settings[7] as f64)));
        }
        if settings[5]>0{light=plus(light,scale(mulf(component(reflection,c),component(reflection,3)),0.19));}
        let hdr=mulf(vignette,plus(mulf(light,ao),scale(bloom[c],0.24/(taps as f64))));
        let aces=divf(mulf(hdr,plus(scale(hdr,2.51),lit(0.03))),plus(mulf(hdr,plus(scale(hdr,2.43),lit(0.59))),lit(0.14)));
        smooth[c]=branchValue(ext(31,sat(aces)),component(orig,c),ui);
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
    let visible=mulf(sat(scale(subf(lit(0.092),ext(4,plane)),16.0)),sat(scale(subf(d,lit(1.0)),0.47)));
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
        let uv=fresh();op(5,80);word(51);word(uv);word(sx);word(sy);
        let sample=fresh();op(7,88);word(4);word(sample);word(56);word(uv);word(2);word(lit(0.0));
        let target=component(sample,3);
        let delta=ext(4,subf(ext(31,subf(sq(z),scale(mulf(mulf(d,step),sq(mulf(dy,invLength))),4.0))),target));
        let confidence=mulf(sat(scale(sy,10.0)),sat(inv(scale(delta,1.0/(0.36+r*1.15)))));
        let weight=mulf(inv(found),mulf(confidence,sat(scale(subf(target,d),1.6))));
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
