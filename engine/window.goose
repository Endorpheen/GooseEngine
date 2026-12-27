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
fn openWindow(){
    display=XOpenDisplay(0);
    if display==0 {puts(cs("X11 unavailable. Set DISPLAY or use GOOSE_BATCH=1.\0"));finish(6);}
    let s=XDefaultScreen(display);
    let depth=XDefaultDepth(display,s);
    if depth!=24 && depth!=32 {finish(7);}
    window=XCreateSimpleWindow(display,XRootWindow(display,s),0,0,width,height,0,0,0);
    gc=XDefaultGC(display,s);
    imageHandle=XCreateImage(display,XDefaultVisual(display,s),depth,2,0,pixelMap,width,height,32,width*4);
    event=record(0);mouse=record(0);label=record(0);
    let empty=record(0);
    let pix=XCreateBitmapFromData(display,window,addr(empty),8,8);
    blank=XCreatePixmapCursor(display,pix,pix,addr(empty),addr(empty),0,0);
    closeAtom=XInternAtom(display,cs("WM_DELETE_WINDOW\0"),0);
    wide(empty,closeAtom);XSetWMProtocols(display,window,addr(empty),1);
    XStoreName(display,window,cs("Fried Goose Arena  /  Goose Engine\0"));
    XSelectInput(display,window,15+2097152);
    XMapWindow(display,window);XSync(display,0);
}
fn grab(){
    if XGrabPointer(display,window,0,12,1,1,window,blank,0)==0{
        captured=true;
        XWarpPointer(display,0,window,0,0,0,0,width/2,height/2);
    }
}
fn input(){
    while XPending(display)>0{
        XNextEvent(display,addr(event));
        let kind=get(event);
        let code=get(event+84);
        if kind==33 && read64(event+56)==closeAtom {running=false;}
        if kind==2 || kind==3 {
            if code<256 {keys[code]=kind==2;}
            if code==9 {running=false;}
        }
        if kind==4 && code==1 {if !captured {grab();}trigger=true;pressed=true;}
        if kind==5 && code==1 {trigger=false;}
        if kind==10 {
            captured=false;trigger=false;XUngrabPointer(display,0);
            var j:i64=0;
            while j<256{keys[j]=false;j+=1;}
        }
    }
    if captured {
        XQueryPointer(display,window,addr(mouse),addr(mouse+8),addr(mouse+16),addr(mouse+20),addr(mouse+24),addr(mouse+28),addr(mouse+32));
        let dx=get(mouse+24)-width/2;let dy=get(mouse+28)-height/2;
        if dx!=0 || dy!=0 {
            yaw+=(dx as f64)*0.0025;
            pitch=clamp(pitch-(dy as f64)*0.0025,-1.47,1.47);
            XWarpPointer(display,0,window,0,0,0,0,width/2,height/2);
        }
    }
}
fn axis(a:i64,b:i64)->f64{
    var v:f64=0.0;
    if keys[a]{v+=1.0;}
    if keys[b]{v-=1.0;}
    return v;
}
fn stats(fps:f64){
    let ms=(10000.0/fps) as i64;
    labelLength=snprintf(addr(label),250,cs("GOOSE ENGINE   /   %ld FPS   %ld.%ld ms   /   HITS %ld\0"),fps as i64,ms/10,ms%10,hits) as i64;
}
fn present(){
    XPutImage(display,window,gc,imageHandle,0,0,0,0,width,height);
    XSetForeground(display,gc,0x100c10);
    XFillRectangle(display,window,gc,16,16,labelLength*6+28,28);
    XSetForeground(display,gc,0xff5414);
    XFillRectangle(display,window,gc,16,16,4,28);
    XSetForeground(display,gc,0xffedae);
    XDrawString(display,window,gc,31,34,addr(label),labelLength);
    if !captured {
        XSetForeground(display,gc,0x100c10);
        XFillRectangle(display,window,gc,16,height-49,362,31);
        XSetForeground(display,gc,0xffcb71);
        XDrawString(display,window,gc,29,height-29,cs("CLICK TO AIM   /   WASD   SPACE   LMB FIRE   ESC EXIT\0"),53);
    }
    let x=width/2;let y=height/2;
    XSetForeground(display,gc,0x141016);
    XFillRectangle(display,window,gc,x-2,y-2,5,5);
    XSetForeground(display,gc,0x8cffff);
    XFillRectangle(display,window,gc,x-1,y-1,3,3);
    XSync(display,0);
}
