// The light transform and static caster range remain fixed between rebuilds.
// Copy the full D32 surface and draw every moving caster over the copy.
extern fn vkCmdCopyImage(cb:i64,src:i64,from:i64,dst:i64,to:i64,n:i64,regions:i64);
var staticDepth:i64=0;
var loadPass:i64=0;
var loadInfo:i64=0;
var staticReady:bool=false;
var depthBarrier:i64=0;
var depthCopy:i64=0;
fn prepareStaticDepth(rp:i64,attachment:i64){
    if option("GOOSE_SHADOW_CACHE\0",1)==0{return;}
    staticReady=false;
    let w=width;let h=height;width=lightSize;height=lightSize;
    staticDepth=target(126,35,2);width=w;height=h;
    put(attachment+12,0);put(attachment+28,3);
    let out=record(0);
    check(vkCreateRenderPass(device,addr(rp),0,addr(out)));loadPass=read64(out);
    loadInfo=record(0);memcpy(addr(loadInfo),addr(lightInfo),80);wide(loadInfo+16,loadPass);
    depthBarrier=record(45);put(depthBarrier+32,4294967295);put(depthBarrier+36,4294967295);
    put(depthBarrier+48,2);put(depthBarrier+56,1);put(depthBarrier+64,1);
    depthCopy=record(2);put(depthCopy+12,1);put(depthCopy+28,2);put(depthCopy+40,1);
    put(depthCopy+56,lightSize);put(depthCopy+60,lightSize);put(depthCopy+64,1);
}
fn transitionDepth(targetID:i64,old:i64,next:i64,a:i64,b:i64,src:i64,dst:i64){
    let h=depthBarrier;wide(h+40,read64(targetID+8));put(h+24,old);put(h+28,next);
    put(h+16,src);put(h+20,dst);
    vkCmdPipelineBarrier(commands,a,b,0,0,0,0,0,1,addr(h));
}
fn beginLight(info:i64){
    vkCmdBeginRenderPass(commands,addr(info),0);
    vkCmdBindPipeline(commands,0,lightPipe);vkCmdPushConstants(commands,lightLayout,17,0,128,addr(lightMatrix));
    vkCmdBindVertexBuffers(commands,0,1,addr(vertices),addr(vertices+8));
}
fn cachedCasters(){
    if !staticReady{
        beginLight(lightInfo);vkCmdDraw(commands,casterEnd-3,1,3,0);vkCmdEndRenderPass(commands);
        transitionDepth(lightDepth,4,6,768,4096,1024,2048);
        transitionDepth(staticDepth,0,7,1,4096,0,4096);
        vkCmdCopyImage(commands,read64(lightDepth+8),6,read64(staticDepth+8),7,1,addr(depthCopy));
        transitionDepth(staticDepth,7,6,4096,4096,4096,2048);
        staticReady=true;
    }
    transitionDepth(lightDepth,0,7,4096,4096,0,4096);
    vkCmdCopyImage(commands,read64(staticDepth+8),6,read64(lightDepth+8),7,1,addr(depthCopy));
    transitionDepth(lightDepth,7,3,4096,768,4096,1536);
    beginLight(loadInfo);
}
fn closeStaticDepth(){
    if staticDepth==0{return;}
    vkDestroyRenderPass(device,loadPass,0);
    vkDestroyImageView(device,read64(staticDepth),0);vkDestroyImage(device,read64(staticDepth+8),0);
    staticDepth=0;staticReady=false;
}
