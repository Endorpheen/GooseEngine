extern fn vkCreateXlibSurfaceKHR(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkDestroySurfaceKHR(a:i64,b:i64,c:i64);
extern fn vkGetPhysicalDeviceSurfaceSupportKHR(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkGetPhysicalDeviceSurfaceCapabilitiesKHR(a:i64,b:i64,c:i64)->i32;
extern fn vkGetPhysicalDeviceSurfaceFormatsKHR(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkGetPhysicalDeviceSurfacePresentModesKHR(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkCreateSwapchainKHR(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkDestroySwapchainKHR(a:i64,b:i64,c:i64);
extern fn vkGetSwapchainImagesKHR(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkAcquireNextImageKHR(a:i64,b:i64,c:i64,d:i64,e:i64,f:i64)->i32;
extern fn vkQueuePresentKHR(a:i64,b:i64)->i32;
extern fn vkCreateSemaphore(a:i64,b:i64,c:i64,d:i64)->i32;
extern fn vkDestroySemaphore(a:i64,b:i64,c:i64);
extern fn vkCmdPipelineBarrier(a:i64,b:i64,c:i64,d:i64,e:i64,f:i64,g:i64,h:i64,i:i64,j:i64);
extern fn vkCmdBlitImage(a:i64,b:i64,c:i64,d:i64,e:i64,f:i64,g:i64,h:i64);
var surface:i64=0;
var chain:i64=0;
var swapImages:i64=0;
var swapIndex:i64=0;
var swapReady:i64=0;
var swapDone:i64=0;
var presentInfo:i64=0;
var transfer:i64=0;
var transition:i64=0;
var direct:bool=false;
var rebuild:bool=false;
var displayW:i64=1280;
var displayH:i64=720;
fn instanceExtensions(ci:i64){
    direct=display!=0 && preferWSI;
    if direct{
        let ex=record(0);wide(ex,cs("VK_KHR_surface\0"));wide(ex+8,cs("VK_KHR_xlib_surface\0"));
        put(ci+48,2);linkAt(ci+56,ex);
    }
}
fn deviceExtensions(dc:i64,physical:i64,family:i64){
    if !direct{return;}
    let sc=record(1000004000);wide(sc+24,display);wide(sc+32,window);
    let out=record(0);
    if vkCreateXlibSurfaceKHR(instance,addr(sc),0,addr(out))!=0 {direct=false;return;}
    surface=read64(out);
    check(vkGetPhysicalDeviceSurfaceSupportKHR(physical,family,surface,addr(out)));
    if get(out)==0 {direct=false;return;}
    wide(out,cs("VK_KHR_swapchain\0"));put(dc+48,1);linkAt(dc+56,out);
}
fn swapInit(physical:i64){
    slowPresents=0;canSwitch=false;
    if direct && width==displayW && height==displayH && getenv(cs("GOOSE_WSI\0"))==0 && option("GOOSE_SHM\0",1)!=0 {
        canSwitch=XShmQueryExtension(display)!=0;
    }
    if !direct{return;}
    let caps=record(0);
    check(vkGetPhysicalDeviceSurfaceCapabilitiesKHR(physical,surface,addr(caps)));
    if (get(caps+48)&2)==0 {direct=false;return;}
    let count=record(30);let list=record(0);
    check(vkGetPhysicalDeviceSurfaceFormatsKHR(physical,surface,addr(count),addr(list)));
    var i:i64=0;
    while i<get(count) && get(list+8*i)!=44{i+=1;}
    if i==get(count){direct=false;return;}
    let sc=record(1000001000);wide(sc+24,surface);
    var n=get(caps)+1;
    if get(caps+4)>0 && n>get(caps+4){n=get(caps+4);}
    put(sc+32,n);put(sc+36,44);put(sc+40,get(list+8*i+4));
    let w=get(caps+8);let h=get(caps+12);
    if w==0 || h==0 || w>65535 {direct=false;return;}
    put(sc+44,w);put(sc+48,h);put(sc+52,1);put(sc+56,2);put(sc+80,get(caps+40));
    let alpha=get(caps+44);put(sc+84,alpha&(0-alpha));
    put(count,32);check(vkGetPhysicalDeviceSurfacePresentModesKHR(physical,surface,addr(count),addr(list)));
    var mode:i64=2;i=0;
    if settings[2]==0 {
        while i<get(count){if get(list+4*i)<mode{mode=get(list+4*i);}i+=1;}
    }
    put(sc+88,mode);put(sc+92,1);
    let out=record(0);
    if vkCreateSwapchainKHR(device,addr(sc),0,addr(out))!=0 {direct=false;return;}
    chain=read64(out);swapImages=record(0);put(count,32);
    check(vkGetSwapchainImagesKHR(device,chain,addr(count),addr(swapImages)));
    logNum("Vulkan swapchain width %ld\n\0",w);logNum("Present mode %ld\n\0",mode);
    swapIndex=record(0);swapReady=record(0);swapDone=record(0);
    let sem=record(9);
    check(vkCreateSemaphore(device,addr(sem),0,addr(swapReady)));
    presentCount=get(count);
    var j:i64=0;
    while j<presentCount{check(vkCreateSemaphore(device,addr(sem),0,addr(swapDone+j*8)));j+=1;}
    renderFence=record(0);check(vkCreateFence(device,addr(record(8)),0,addr(renderFence)));
    put(submit+16,1);linkAt(submit+24,swapReady);linkAt(submit+32,swapReady+8);put(swapReady+8,4096);
    put(submit+56,1);linkAt(submit+64,swapDone);
    presentInfo=record(1000001001);
    put(presentInfo+16,1);linkAt(presentInfo+24,swapDone);put(presentInfo+32,1);
    linkAt(presentInfo+40,out);linkAt(presentInfo+48,swapIndex);
    transfer=record(1);put(transfer+12,1);put(transfer+28,width);put(transfer+32,height);put(transfer+36,1);
    put(transfer+40,1);put(transfer+52,1);put(transfer+68,w);put(transfer+72,h);put(transfer+76,1);
    transition=record(45);put(transition+32,4294967295);put(transition+36,4294967295);
    put(transition+48,1);put(transition+56,1);put(transition+64,1);
}
fn acquire()->bool{
    if !direct{return true;}
    let r=vkAcquireNextImageKHR(device,chain,-1,read64(swapReady),0,addr(swapIndex));
    if r== -1000001004 {rebuild=true;return false;}
    if r!=1000001003 {check(r);}
    let semaphore=swapDone+8*get(swapIndex);
    linkAt(submit+64,semaphore);linkAt(presentInfo+24,semaphore);
    return true;
}
fn swapCopy(){
    let h=read64(swapImages+8*get(swapIndex));
    let b=transition;wide(b+40,h);put(b+16,0);put(b+20,4096);put(b+24,0);put(b+28,7);
    vkCmdPipelineBarrier(commands,1,4096,0,0,0,0,0,1,addr(b));
    vkCmdBlitImage(commands,colorImage,6,h,7,1,addr(transfer),1);
    let a=b+96;
    memcpy(addr(a),addr(b),72);put(a+16,4096);put(a+20,0);put(a+24,7);put(a+28,1000001002);
    vkCmdPipelineBarrier(commands,4096,8192,0,0,0,0,0,1,addr(a));
}
fn swapPresent(){
    waitStart();
    let began=now();
    let r=vkQueuePresentKHR(queue,addr(presentInfo));
    waitEnd(10);
    if canSwitch{
        let seconds=now()-began;
        if seconds>0.026{slowPresents+=1;}else if slowPresents>0{slowPresents-=1;}
        if slowPresents>=16{
            preferShared=true;rebuild=true;puts(cs("Persistent X11 presentation stalls. Switching to shared memory at the same extent.\0"));
        }
    }
    if r== -1000001004 {rebuild=true;}else if r!=1000001003{check(r);}
}
fn swapClose(){
    if chain!=0 {
        vkDestroySemaphore(device,read64(swapReady),0);var j:i64=0;while j<presentCount{vkDestroySemaphore(device,read64(swapDone+8*j),0);j+=1;}
        vkDestroyFence(device,read64(renderFence),0);renderFence=0;
        vkDestroySwapchainKHR(device,chain,0);chain=0;
    }
    if surface!=0{vkDestroySurfaceKHR(instance,surface,0);surface=0;}
}
extern fn vkCreateFence(d:i64,info:i64,alloc:i64,out:i64)->i32;
extern fn vkDestroyFence(d:i64,fence:i64,alloc:i64);
extern fn vkWaitForFences(d:i64,n:i64,fences:i64,all:i64,timeout:i64)->i32;
extern fn vkResetFences(d:i64,n:i64,fences:i64)->i32;
var renderFence:i64=0;
var preferShared:bool=false;var slowPresents:i64=0;var canSwitch:bool=false;
var presentCount:i64=0;
var pendingDraw:bool=false;
fn awaitDraw(){
    if !pendingDraw{return;}
    waitStart();
    check(vkWaitForFences(device,1,addr(renderFence),1,-1));
    waitEnd(7);readStamps();check(vkResetFences(device,1,addr(renderFence)));
    pendingDraw=false;
}
fn finishWSI(){
    if direct{awaitDraw();check(vkQueueWaitIdle(queue));}
}
