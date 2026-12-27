// Alternate full-size output images so the transfer queue can copy the last
// frame while graphics renders the next one. Each slot has a completion fence.
var transferFamily:i64= -1;
var familyIndices:i64=0;
var dma:bool=false;
var copyQueue:i64=0;
var extraColor:i64=0;
var extraFrame:i64=0;
var transferPool:i64=0;
var transferLists:i64=0;
var transferQueries:i64=0;
var transferTime:f64=0.0;
var transfers:i64=0;
var copySlots:i64=0;
fn enableTransfer(dc:i64,q:i64,props:i64,n:i64,family:i64){
    transferFamily= -1;dma=false;
    if !shared || option("GOOSE_DMA\0",1)==0 || option("GOOSE_OVERLAP\0",1)==0{return;}
    var i:i64=0;
    while i<n{
        let p=props+24*i;
        if (get(p)&7)==4 && get(p+8)==64{
            transferFamily=i;break;
        }
        i+=1;
    }
    if transferFamily<0{return;}
    // Device queue records occupy 40 bytes. Place priorities outside both.
    linkAt(q+32,q+96);put(q+96,0x3f800000);
    put(q+40,2);put(q+60,transferFamily);put(q+64,1);linkAt(q+72,q+96);
    put(dc+20,2);familyIndices=record(family);put(familyIndices+4,transferFamily);
    dma=true;
}
fn setupTransfer(){
    if !dma{return;}
    let out=record(0);vkGetDeviceQueue(device,transferFamily,0,addr(out));copyQueue=read64(out);
    let primary=colorImage;
    extraColor=target(44,17,1);colorImage=primary;
    let fb=record(37);wide(fb+24,renderPass);put(fb+32,1);linkAt(fb+40,extraColor);
    put(fb+48,width);put(fb+52,height);put(fb+56,1);
    check(vkCreateFramebuffer(device,addr(fb),0,addr(out)));extraFrame=read64(out);
    let poolInfo=record(39);put(poolInfo+20,transferFamily);
    check(vkCreateCommandPool(device,addr(poolInfo),0,addr(out)));transferPool=read64(out);
    let alloc=record(40);wide(alloc+16,transferPool);put(alloc+28,2);
    transferLists=record(0);check(vkAllocateCommandBuffers(device,addr(alloc),addr(transferLists)));
    if queryPool!=0{
        let qi=record(11);put(qi+20,2);put(qi+24,4);
        check(vkCreateQueryPool(device,addr(qi),0,addr(out)));transferQueries=read64(out);
    }
    copySlots=record(0);cursor+=256;
    var i:i64=0;
    while i<2 {
        let s=copySlots+i*256;let cmd=read64(transferLists+i*8);
        check(vkCreateSemaphore(device,addr(record(9)),0,addr(s)));
        check(vkCreateFence(device,addr(record(8)),0,addr(s+8)));
        let info=s+32;put(info,4);put(info+16,1);linkAt(info+24,s);put(s+16,1);linkAt(info+32,s+16);
        put(info+40,1);linkAt(info+48,transferLists+i*8);
        let area=record(0);memcpy(addr(area),addr(region),56);wide(area,i*pixelStride);
        var source=colorImage;if i==1{source=read64(extraColor+8);}
        check(vkBeginCommandBuffer(cmd,addr(record(42))));
        if transferQueries!=0{vkCmdWriteTimestamp(cmd,1,transferQueries,i*2);}
        vkCmdCopyImageToBuffer(cmd,source,6,read64(pixels),1,addr(area));
        if transferQueries!=0{vkCmdWriteTimestamp(cmd,8192,transferQueries,i*2+1);}
        check(vkEndCommandBuffer(cmd));i+=1;
    }
    put(submit+56,1);
    puts(cs("Dedicated transfer queue / two full-resolution targets\0"));
}
fn chooseOutput(){
    if !dma{return;}
    if slot==0{wide(passInfo+24,framebuffer);}else{wide(passInfo+24,extraFrame);}
    linkAt(submit+64,copySlots+256*slot);
    if transferQueries!=0{vkCmdResetQueryPool(commands,transferQueries,slot*2,2);}
}
fn sendCopy(){
    let s=copySlots+slot*256;
    check(vkQueueSubmit(copyQueue,1,addr(s+32),read64(s+8)));
}
fn waitCopy(i:i64){
    if !dma{return;}
    let s=copySlots+256*i;
    check(vkWaitForFences(device,1,addr(s+8),1,-1));
    check(vkResetFences(device,1,addr(s+8)));
    if transferQueries!=0 && vkGetQueryPoolResults(device,transferQueries,2*i,2,16,addr(s+128),8,1)==0{
        transferTime+=(read64(s+136)-read64(s+128)) as f64*stampScale;transfers+=1;
    }
}
fn closeTransfer(){
    if !dma{return;}
    check(vkQueueWaitIdle(copyQueue));
    if transferQueries!=0{vkDestroyQueryPool(device,transferQueries,0);transferQueries=0;}
    vkDestroyCommandPool(device,transferPool,0);
    var i:i64=0;while i<2{
        let s=copySlots+256*i;vkDestroySemaphore(device,read64(s),0);vkDestroyFence(device,read64(s+8),0);i+=1;
    }
    vkDestroyFramebuffer(device,extraFrame,0);
    vkDestroyImageView(device,read64(extraColor),0);vkDestroyImage(device,read64(extraColor+8),0);dma=false;
}
