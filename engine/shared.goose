// MIT-SHM fallback for a local X server without accelerated WSI.
// Import an isolated 0600 segment as an external Vulkan transfer destination.
extern fn XShmQueryExtension(d:i64)->i32;
extern fn XShmCreateImage(d:i64,v:i64,depth:i64,format:i64,data:i64,info:i64,w:i64,h:i64)->i64;
extern fn XShmAttach(d:i64,s:i64)->i32;
extern fn XShmDetach(d:i64,s:i64)->i32;
extern fn XShmPutImage(d:i64,w:i64,g:i64,img:i64,x:i64,y:i64,a:i64,b:i64,c:i64,h:i64,event:i64)->i32;
extern fn shmget(key:i32,size:i64,flags:i32)->i32;
extern fn shmat(id:i32,address:i64,flags:i32)->i64;
extern fn shmdt(address:i64)->i32;
extern fn shmctl(id:i32,cmd:i32,b:i64)->i32;
extern fn vkGetDeviceProcAddr(d:i64,name:i64)->u64;
extern fn vkEnumerateDeviceExtensionProperties(physical:i64,layer:i64,count:i64,props:i64)->i32;
extern fn strcmp(a:i64,b:i64)->i32;
type HostProperties=c_fnptr(i64,i64,i64,i64)->i32;
var shared:bool=false;
var inFlight:bool=false;
var secondImage:i64=0;
var slot:i64=0;
var pixelStride:i64=0;
var overlap:bool=false;
var dynamicBase:i64=0;
var previousReady:bool=false;
var segment:i64=0;
var shmData:i64=0;
fn enableShared(dc:i64,physical:i64){
    shared=false;
    if display==0 || direct || option("GOOSE_SHM\0",1)==0{return;}
    if XShmQueryExtension(display)==0{return;}
    let n=record(0);let name=cs("VK_EXT_external_memory_host\0");
    if vkEnumerateDeviceExtensionProperties(physical,0,addr(n),0)!=0 || get(n)>800{return;}
    let list=cursor;
    if vkEnumerateDeviceExtensionProperties(physical,0,addr(n),addr(list))!=0{return;}
    var i:i64=0;
    while i<get(n){
        if strcmp(addr(list+i*260),name)==0{shared=true;break;}
        i+=1;
    }
    memset(addr(list),0,get(n)*260);
    if shared{
        wide(n,name);wide(n+8,cs("VK_KHR_external_memory\0"));
        put(dc+48,2);linkAt(dc+56,n);
    }
}
fn tryShared()->bool{
    let proc=vkGetDeviceProcAddr(device,cs("vkGetMemoryHostPointerPropertiesEXT\0"));
    if proc==0{return false;}
    let query=unsafe_c_fnptr<HostProperties>(unsafe_c_ptr<c_ptr<void>>(proc));
    pixelStride=((width*height*4+65535)/65536)*65536;
    var bytes=pixelStride;if option("GOOSE_OVERLAP\0",1)!=0{bytes*=2;}
    segment=record(0);
    let id=shmget(0,bytes,896);
    if id<0{return false;}
    shmData=shmat(id,0,0);
    if shmData== -1 {shmctl(id,0,0);shmData=0;return false;}
    shmctl(id,0,0);
    put(segment+8,id as i64);wide(segment+16,shmData);put(segment+24,1);
    let prop=record(1000178001);
    if query(device,128,shmData,addr(prop))!=0 {return false;}
    let bi=record(12);let external=record(1000072000);put(external+16,128);
    linkAt(bi+8,external);wide(bi+24,bytes);put(bi+32,2);
    pixels=record(0);
    if vkCreateBuffer(device,addr(bi),0,addr(pixels))!=0{return false;}
    let req=record(0);vkGetBufferMemoryRequirements(device,read64(pixels),addr(req));
    var i:i64=0;
    while i<get(memoryTypes){
        if (get(req+16)&get(prop+16)&(1<<i))!=0 && (get(memoryTypes+4+i*8)&6)==6{break;}
        i+=1;
    }
    if i==get(memoryTypes) || read64(req)>bytes {vkDestroyBuffer(device,read64(pixels),0);return false;}
    let ai=record(5);wide(ai+16,bytes);put(ai+24,i);
    let imp=record(1000178000);put(imp+16,128);wide(imp+24,shmData);linkAt(ai+8,imp);
    let out=record(0);
    if vkAllocateMemory(device,addr(ai),0,addr(out))!=0{vkDestroyBuffer(device,read64(pixels),0);return false;}
    let m=read64(out);
    wide(allocations+8*get(allocations)+8,m);put(allocations,get(allocations)+1);
    check(vkBindBufferMemory(device,read64(pixels),m,0));pixelMap=shmData;
    imageHandle=XShmCreateImage(display,XDefaultVisual(display,screen),XDefaultDepth(display,screen),2,shmData,addr(segment),width,height);
    if bytes>pixelStride{secondImage=XShmCreateImage(display,XDefaultVisual(display,screen),XDefaultDepth(display,screen),2,shmData+pixelStride,addr(segment),width,height);}
    overlap=secondImage!=0 && option("GOOSE_OVERLAP\0",1)!=0;
    if imageHandle==0 || XShmAttach(display,addr(segment))==0 {finish(17);}
    XSync(display,0);puts(cs("Vulkan host import / MIT-SHM\0"));
    return true;
}
fn outputBuffer(){
    if shared && tryShared(){return;}
    shared=false;
    pixels=buffer(width*height*4,2);
    pixelMap=bindResource(read64(pixels),false);
}
fn releaseShared(){
    if secondImage!=0 {XFree(secondImage);secondImage=0;}
    overlap=false;slot=0;dynamicBase=0;previousReady=false;
    if shared {XShmDetach(display,addr(segment));XSync(display,0);shared=false;}
    if shmData!=0{shmdt(shmData);shmData=0;}
}
extern fn XFlush(d:i64)->i32;
var displaying:i64= -1;
fn finishDisplay(){if displaying>=0{XSync(display,0);displaying= -1;}}
fn displayShared(index:i64){
    waitCopy(index);
    var image=imageHandle;
    if index==1{image=secondImage;}
    XShmPutImage(display,window,gc,image,0,0,0,0,width,height,0);
    if overlap {XFlush(display);displaying=index;}else{XSync(display,0);}
}
fn drainFrames(){
    finishWSI();
    if inFlight {
        check(vkQueueWaitIdle(queue));readStamps();
        displayShared(1-slot);finishDisplay();
        inFlight=false;previousReady=false;
    }
}
