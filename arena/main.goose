extern fn getrusage(who:i32,data:i64)->i32;
extern fn getpid()->i32;
extern fn dlopen(name:i64,mode:i64)->i64;
extern fn dlsym(lib:i64,name:i64)->i64;
type InitFn=c_fnptr()->i32;
type DeviceFn=c_fnptr(i64,i64)->i32;
type ProcessFn=c_fnptr(i64,i64,i64)->i32;
fn memoryReport(){
    let scratch=record(0);cursor+=8192;
    getrusage(0,addr(scratch));
    logNum("Peak RSS KiB %ld\n\0",read64(scratch+32));
    let lib=dlopen(cs("libnvidia-ml.so.1\0"),1);
    if lib==0{return;}
    let init=dlsym(lib,cs("nvmlInit_v2\0"));
    let dev=dlsym(lib,cs("nvmlDeviceGetHandleByIndex_v2\0"));
    let procs=dlsym(lib,cs("nvmlDeviceGetGraphicsRunningProcesses_v3\0"));
    if init==0 || dev==0 || procs==0{return;}
    let start=unsafe_c_fnptr<InitFn>(unsafe_c_ptr<c_ptr<void>>(init as u64));
    let handle=unsafe_c_fnptr<DeviceFn>(unsafe_c_ptr<c_ptr<void>>(dev as u64));
    let query=unsafe_c_fnptr<ProcessFn>(unsafe_c_ptr<c_ptr<void>>(procs as u64));
    if start()!=0 || handle(0,addr(scratch))!=0{return;}
    put(scratch+8,256);
    if query(read64(scratch),addr(scratch+8),addr(scratch+16))!=0{return;}
    var i:i64=0;
    while i<get(scratch+8){
        if get(scratch+16+24*i)==(getpid() as i64){logNum("NVML graphics bytes %ld\n\0",read64(scratch+24+24*i));}
        i+=1;
    }
}
fn main(){
    width=option("GOOSE_WIDTH\0",1280);height=width*9/16;
    if width<640 || width>3840 {finish(8);}
    let batch=option("GOOSE_BATCH\0",0);
    var frames=option("GOOSE_FRAMES\0",0);
    let shot=option("GOOSE_SHOT\0",0);
    if batch!=0 && frames==0 {frames=100;}
    initRenderer();matrix=record(0);foundry();
    eyeY=1.72;eyeZ=-5.4;
    if shot==2 {eyeX=6.37;eyeZ=-3.4;eyeY=2.58;yaw=-1.05;pitch=-0.14;}
    if shot==3 {eyeX=-2.3;eyeZ=-3.67;yaw=0.54;pitch=0.023;}
    if batch==0 {openWindow();}
    var t:f64=0.0;
    var start=now();var prev=start;var last=start;
    var n:i64=0;var interval:i64=0;
    var apex:f64=0.0;
    while running {
        let clock=now();
        let delta=minf(0.06,clock-prev);prev=clock;
        if batch==0 {input();}
        var remaining=delta;
        while remaining>0.0{
            let dt=minf(remaining,0.008);
            t+=dt;
            if shot==0 {movePlayer(dt,axis(25,39),axis(40,38),keys[65]);}
            animate(t);updateActors(dt,trigger || pressed || keys[37]);pressed=false;
            remaining-=dt;
        }
        camera();effects(t);draw();
        apex=maxf(apex,feet);
        if batch==0 {
            if (n==1 || clock-last>=0.5) {stats((interval as f64)/(clock-last));last=clock;interval=0;}
            present();
        }
        if shot!=0 && n==0 {
            running=false;
            if shot==1 {capture("screenshots/altar.bmp\0");}
            if shot==2 {capture("screenshots/gallery.bmp\0");}
            if shot==3 {capture("screenshots/fire.bmp\0");}
        }
        n+=1;interval+=1;
        if n==30 {start=now();}
        if frames>0 && n>=frames+30 {running=false;}
    }
    if n>30{
        let seconds=now()-start;
        logNum("Width %ld\n\0",width);logNum("Frames %ld\n\0",n-30);
        logNum("Elapsed us %ld\n\0",(seconds*1000000.0) as i64);
        logNum("FPS x100 %ld\n\0",((n-30) as f64*100.0/seconds) as i64);
        logNum("Frame us %ld\n\0",(seconds*1000000.0/((n-30) as f64)) as i64);
        logNum("Hits %ld\n\0",hits);
        logNum("Max feet mm %ld\n\0",(apex*1000.0) as i64);
        logNum("End Z mm %ld\n\0",(eyeZ*1000.0) as i64);
        logNum("Yaw mrad %ld\n\0",(yaw*1000.0) as i64);
        if frames>0 {memoryReport();}
    }
    if display!=0 {XCloseDisplay(display);}
    shutdownRenderer();
    finish(0);
}
