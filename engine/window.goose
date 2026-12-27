extern fn XOpenDisplay(s:i64)->i64;
extern fn XDefaultScreen(d:i64)->i64;
extern fn XRootWindow(d:i64,s:i64)->i64;
extern fn XDefaultVisual(d:i64,s:i64)->i64;
extern fn XDefaultDepth(d:i64,s:i64)->i64;
extern fn XDefaultGC(d:i64,s:i64)->i64;
extern fn XCreateSimpleWindow(d:i64,parent:i64,x:i64,y:i64,w:i64,h:i64,b:i64,c:i64,f:i64)->i64;
extern fn XCreateImage(d:i64,v:i64,depth:i64,format:i64,o:i64,p:i64,w:i64,h:i64,alignBits:i64,stride:i64)->i64;
extern fn XStoreName(d:i64,w:i64,s:i64)->i64;
extern fn XMapWindow(d:i64,w:i64)->i64;
extern fn XSelectInput(d:i64,w:i64,m:i64)->i64;
extern fn XInternAtom(d:i64,s:i64,b:i64)->i64;
extern fn XSetWMProtocols(d:i64,w:i64,a:i64,n:i64)->i64;
extern fn XPending(d:i64)->i32;
extern fn XNextEvent(d:i64,p:i64)->i64;
extern fn XPutImage(d:i64,w:i64,g:i64,img:i64,x:i64,y:i64,a:i64,b:i64,c:i64,h:i64)->i64;
extern fn XSetForeground(d:i64,g:i64,c:i64)->i64;
extern fn XDrawString(d:i64,w:i64,g:i64,x:i64,y:i64,s:i64,n:i64)->i64;
extern fn XFillRectangle(d:i64,w:i64,g:i64,x:i64,y:i64,a:i64,b:i64)->i64;
extern fn XSync(d:i64,discard:i64)->i64;
extern fn XCloseDisplay(d:i64)->i64;
extern fn XWarpPointer(d:i64,s:i64,w:i64,x:i64,y:i64,a:i64,b:i64,u:i64,v:i64)->i64;
extern fn XCreateBitmapFromData(d:i64,w:i64,b:i64,x:i64,y:i64)->i64;
extern fn XCreatePixmapCursor(d:i64,a:i64,b:i64,c:i64,e:i64,x:i64,y:i64)->i64;
extern fn XGrabPointer(d:i64,w:i64,own:i64,mask:i64,p:i64,k:i64,conf:i64,c:i64,t:i64)->i32;
extern fn XUngrabPointer(d:i64,t:i64)->i64;
extern fn XQueryPointer(d:i64,w:i64,a:i64,b:i64,c:i64,e:i64,x:i64,y:i64,m:i64)->i32;
extern fn snprintf(buf:i64,cap:i64,fmt:i64,a:i64,b:i64,c:i64,d:i64)->i32;
var display:i64=0;
var window:i64=0;
var gc:i64=0;
var imageHandle:i64=0;
var event:i64=0;
var mouse:i64=0;
var blank:i64=0;
var closeAtom:i64=0;
var captured:bool=false;
var running:bool=true;
var keys:bool[256];
var trigger:bool=false;
var pressed:bool=false;
var label:i64=0;
var labelLength:i64=0;
extern fn XDisplayWidth(d:i64,s:i64)->i32;
extern fn XDisplayHeight(d:i64,s:i64)->i32;
extern fn XChangeProperty(d:i64,w:i64,p:i64,ty:i64,format:i64,mode:i64,data:i64,n:i64)->i32;
extern fn XRRGetMonitors(d:i64,w:i64,active:i64,n:i64)->i64;
extern fn XRRFreeMonitors(p:i64);
extern fn XFree(p:i64)->i32;
extern fn usleep(us:i32)->i32;
extern fn fread(data:i64,size:i64,count:i64,f:i64)->i64;
var desktopW:i64=1920;
var desktopH:i64=1080;
var batch:i64=0;
var bench:i64=0;
var screen:i64=0;
var focus:bool=true;
var pointerX:i64=0;
var pointerY:i64=0;
var fpsValue:i64=0;
var frameTenths:i64=0;
extern fn XQueryExtension(d:i64,name:i64,major:i64,eventBase:i64,errorBase:i64)->i32;
var preferWSI:bool=true;
var savedCursor:i64=0;
fn openWindow(){
    focus=true;
    let m=record(0);
    var root:i64=0;
    var mx:i64=0;var my:i64=0;
    if batch==0{
        display=XOpenDisplay(0);
        if display==0{puts(cs("X11 or XWayland required.\0"));finish(6);}
        screen=XDefaultScreen(display);root=XRootWindow(display,screen);
        desktopW=XDisplayWidth(display,screen) as i64;desktopH=XDisplayHeight(display,screen) as i64;
        let monitors=XRRGetMonitors(display,root,1,addr(m));
        if monitors!=0{
            var k:i64=0;
            while k<get(m){
                memcpy(addr(m+8),monitors+k*56,48);
                if k==0 || get(m+16)!=0 {
                    mx=get(m+28);my=get(m+32);desktopW=get(m+36);desktopH=get(m+40);
                }
                k+=1;
            }
            XRRFreeMonitors(monitors);
        }
    }
    width=desktopW;height=desktopH;
    if settings[0]==1{width=1280;height=720;}
    if settings[0]==2{width=1920;height=1080;}
    if settings[0]==3{width=2560;height=1440;}
    if settings[0]==4{width=3840;height=2160;}
    if settings[0]==0 && settings[1]==0 {width=1280;height=720;}
    if bench>0 && option("GOOSE_WIDTH\0",0)>0{width=option("GOOSE_WIDTH\0",1280);height=width*9/16;}
    if width<640 || width>8192 || height<360 || height>8192{finish(8);}
    if batch!=0{return;}
    displayW=width;displayH=height;
    if settings[1]!=0 {displayW=desktopW;displayH=desktopH;}
    else {
        if width>desktopW || height>desktopH {displayW=desktopW;displayH=desktopH;}
        mx+=(desktopW-displayW)/2;my+=(desktopH-displayH)/2;
    }
    window=XCreateSimpleWindow(display,root,mx,my,displayW,displayH,0,0,0);
    gc=XDefaultGC(display,screen);
    event=record(0);mouse=record(0);
    let empty=record(0);let pix=XCreateBitmapFromData(display,window,addr(empty),8,8);
    blank=XCreatePixmapCursor(display,pix,pix,addr(empty),addr(empty),0,0);
    closeAtom=XInternAtom(display,cs("WM_DELETE_WINDOW\0"),0);
    wide(empty,closeAtom);XSetWMProtocols(display,window,addr(empty),1);
    XStoreName(display,window,cs("Fried Goose Arena  /  Goose Engine\0"));
    if settings[1]!=0 {
        wide(empty,XInternAtom(display,cs("_NET_WM_STATE_FULLSCREEN\0"),0));
        XChangeProperty(display,window,XInternAtom(display,cs("_NET_WM_STATE\0"),0),4,32,0,addr(empty),1);
    }
    XSelectInput(display,window,15+2097152+64);
    XMapWindow(display,window);XSync(display,0);
    logNum("Fullscreen %ld\n\0",settings[1]);logNum("Display width %ld\n\0",displayW);
}
fn releaseMouse(){
    if display!=0 && captured {XUngrabPointer(display,0);}
    captured=false;trigger=false;pressed=false;
    var i:i64=0;while i<256{keys[i]=false;i+=1;}
}
fn grab(){
    if display!=0 && focus && XGrabPointer(display,window,0,12,1,1,window,blank,0)==0{
        captured=true;
        XWarpPointer(display,0,window,0,0,0,0,displayW/2,displayH/2);
    }
}
fn input(){
    while XPending(display)>0{
        XNextEvent(display,addr(event));
        let kind=get(event);let code=get(event+84);
        if kind==33 && read64(event+56)==closeAtom {running=false;}
        if kind==2 || kind==3 {
            if code<256 {keys[code]=kind==2;}
            if kind==2 {
                if code==36 && (get(event+80)&8)!=0 {settings[1]=1-settings[1];saveSettings();rebuild=true;return;}
                keyAction(code);
            }
        }
        if kind==4 || kind==6 {
            pointerX=get(event+64)*1600/displayW;pointerY=get(event+68)*900/displayH;
            if page!=0 {menuPointer(kind==4 && code==1);}
            else if kind==4 && code==1 {if !captured{grab();}trigger=true;pressed=true;}
        }
        if kind==5 && code==1{trigger=false;}
        if kind==9 {focus=true;}
        if kind==10 && get(event+44)==0 {
            focus=false;releaseMouse();
            if page==0 && bench==0{showPage(2);}
        }
    }
    if captured && page==0{
        XQueryPointer(display,window,addr(mouse),addr(mouse+8),addr(mouse+16),addr(mouse+20),addr(mouse+24),addr(mouse+28),addr(mouse+32));
        let dx=get(mouse+24)-displayW/2;let dy=get(mouse+28)-displayH/2;
        if dx!=0 || dy!=0 {
            let gain=(settings[11] as f64)*0.0005;
            yaw+=(dx as f64)*gain;
            pitch=clamp(pitch-(dy as f64)*gain,-1.47,1.47);
            XWarpPointer(display,0,window,0,0,0,0,displayW/2,displayH/2);
        }
    }
}
fn axis(a:i64,b:i64)->f64{
    var v:f64=0.0;
    if keys[a]{v+=1.0;}
    if keys[b]{v-=1.0;}
    return v;
}
fn startGraphics(){
    cursor=savedCursor;
    memset(addr(cursor),0,1048576-cursor);
    openWindow();
    if display!=0 {
        let extInfo=record(0);
        let dri=XQueryExtension(display,cs("DRI3\0"),addr(extInfo),addr(extInfo+4),addr(extInfo+8));
        let nv=XQueryExtension(display,cs("NV-GLX\0"),addr(extInfo),addr(extInfo+4),addr(extInfo+8));
        var autoMode:i64=0;if dri!=0 || nv!=0 || width!=displayW || height!=displayH {autoMode=1;}
        preferWSI=option("GOOSE_WSI\0",autoMode)!=0;
        if !preferWSI {width=displayW;height=displayH;}
    }
    initRenderer();matrix=record(0);countV=0;buffered=0;total=0;foundry();bakeNavigation();
    if display!=0 && !direct && !shared{
        puts(cs("XPutImage fallback\0"));
        imageHandle=XCreateImage(display,XDefaultVisual(display,screen),XDefaultDepth(display,screen),2,0,pixelMap,width,height,32,width*4);
    }
    if page==0 {grab();}
    rebuild=false;
}
fn stopGraphics(){
    releaseMouse();drainFrames();shutdownRenderer();releaseShared();
    if imageHandle!=0 {XFree(imageHandle);imageHandle=0;}
    if display!=0 {XCloseDisplay(display);display=0;}
}
fn present(){
    if shared{if !overlap{displayShared(0);}else if previousReady {displayShared(slot);}return;}
    if display!=0 && !direct && !shared{
        XPutImage(display,window,gc,imageHandle,0,0,0,0,width,height);XSync(display,0);
    }
}
