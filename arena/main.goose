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
    continuousEyes=option("GOOSE_EYE_PATCH\0",1)!=0;
    if option("GOOSE_POSE_SPACING\0",1)==0{poseStride=1;}
    reuseCorners=option("GOOSE_POSE_CORNERS\0",1)!=0;
    rigidStream=option("GOOSE_RIGID_STREAM\0",1)!=0;
    stageArrival=option("GOOSE_STAGE_ARRIVAL\0",1)!=0;
    pinnedDrapes=option("GOOSE_PINNED_DRAPES\0",1)!=0;
    parallelFabric=option("GOOSE_PARALLEL_FABRIC\0",1)!=0;
    dockPanels=option("GOOSE_DOCK_PANELS\0",1)!=0;
    forgedArmor=option("GOOSE_FORGED_ARMOR\0",1)!=0;
    gpuRacks=option("GOOSE_RACK_GPU\0",1)!=0;rackDetail=option("GOOSE_RACK_DETAIL\0",1)!=0;
    armorLuminance=option("GOOSE_ARMOR_POWER\0",0);
    smoothVanes=option("GOOSE_SMOOTH_VANES\0",1)!=0;
    roundTips=option("GOOSE_ROUND_TIPS\0",1)!=0;
    barkCoordinates=option("GOOSE_BARK_UV\0",1)!=0;
    shapedBill=option("GOOSE_SHAPED_BILL\0",1)!=0;
    fiberBundles=option("GOOSE_FIBER_BUNDLES\0",1)!=0;
    vaneRelief=fiberBundles && option("GOOSE_VANE_RELIEF\0",1)!=0;
    shutterTrails=option("GOOSE_SHUTTER_TRAILS\0",1)!=0;
    tightPlumes=option("GOOSE_PLUME_CAPS\0",1)!=0;earlyVolumes=option("GOOSE_EARLY_VOLUMES\0",1)!=0;
    oracleRules();
    processionSize=option("GOOSE_CROWD\0",216);if processionSize<1 || processionSize>216{finish(184);}
    herdSize=option("GOOSE_HERD\0",8);if herdSize<1 || herdSize>48{finish(217);}
    forestCamera=option("GOOSE_FOREST\0",0);forcedStorm=option("GOOSE_STORM\0",0)!=0;
    inspectPass=option("GOOSE_PASS\0",0);
    batch=option("GOOSE_BATCH\0",0);bench=option("GOOSE_FRAMES\0",0);
    profiling=option("GOOSE_PROFILE\0",0)!=0;
    if bench>0{profiling=true;}
    if bench<0{finish(19);}
    forcedRain=option("GOOSE_RAIN\0",0)!=0;
    let shot=option("GOOSE_SHOT\0",0);
    if shot==19{blinkPreview=option("GOOSE_BLINK_PERCENT\0",-1);}
    var poseFrame:i64=0;if shot==3{poseFrame=option("GOOSE_POSE_FRAME\0",0);if poseFrame<0 || poseFrame>120{finish(19);}}
    var volumeProbe:i64=0;if shot==2{volumeProbe=option("GOOSE_VOLUME_CHECK\0",0);}
    let motionAA=inspectPass==25 && volumeProbe>=42 && volumeProbe<=45;
    if motionAA{poseFrame=16;}
    auditGround=shot>=45 && shot<=51 && option("GOOSE_GROUND_AUDIT\0",0)!=0;
    auditArmor=shot==53 && option("GOOSE_ARMOR_AUDIT\0",0)!=0;
    let sequence=(option("GOOSE_FIXED\0",0)!=0 && bench>0) || shot==9;
    if sequence && shot==0{reentryMode=option("GOOSE_REENTRY\0",0);}
    let replay=sequence && option("GOOSE_REPLAY\0",0)!=0;
    let walking=sequence && option("GOOSE_JOURNEY\0",0)!=0;
    let traverse=sequence && option("GOOSE_TRAVERSE\0",0)!=0;
    if sequence{motionEventCount=option("GOOSE_MOTION_EVENTS\0",0);if motionEventCount>512{finish(156);}}
    let grabFrame=option("GOOSE_SNAPSHOT\0",-1);
    if shot!=0 {batch=1;}
    if batch!=0 && bench==0{bench=100;}
    loadSettings();fontInit();
    if bench!=0{
        if sequence{settings[12]=0;}
        settings[2]=option("GOOSE_SYNC\0",0);settings[13]=0;
        if option("GOOSE_QUALITY\0",2)<0 || option("GOOSE_QUALITY\0",2)>3{finish(19);}
        var k:i64=3;while k<=7{settings[k]=option("GOOSE_QUALITY\0",2);k+=1;}
    }
    bossOnly=bench>0 && (option("GOOSE_BOSS\0",0)!=0 || (shot>=2 && shot<=8));
    openBank();openSound();openHydrology();startWorker();startGeometry(unsafe_c_callback<MixerEntry>(featherJob));startRigs(unsafe_c_callback<MixerEntry>(visitorWorker));if profiling{initMetrics();}savedCursor=cursor;
    if option("GOOSE_PLAY\0",0)!=0 || (bench!=0 && shot!=1 && option("GOOSE_MENU\0",0)==0){startGame(false);}
    if replay || traverse || shot==9{finalReplayStart();}
    startGraphics();
    let reel=option("GOOSE_FILM\0",0);
    filmFixed=sequence && shot==0 && reel>=1 && reel<=3;
    if reel>=1 && reel<=3{beginFilm(reel);if shot==15{filmPreview=true;filmTime=(option("GOOSE_CUE\0",1) as f64)*0.001;}}
    if shot==3{eyeX= -0.94;eyeZ= -3.27;yaw=0.165;pitch=0.235;}
    if auditArmor && option("GOOSE_ARMOR_AUDIT\0",0)==2{collectTestArmor();}
    if shot==53{eyeX=0.0;eyeY=1.05;eyeZ= -11.38;yaw=0.0;pitch= -0.206;}
    if shot>=54 && shot<=57{
        let station=shot-54;yaw=0.91;pitch= -0.174;eyeY=rackY(station)+1.27;
        eyeX=rackX(station)-1.48*sin(yaw);eyeZ=rackZ(station)-1.48*cos(yaw);
    }
    if shot==4{eyeX=27.32;eyeZ= -13.1;eyeY=5.32;yaw= -1.02;pitch= -0.238;}
    if shot==5{eyeX= -0.4;eyeZ= -21.4;eyeY=5.32;yaw=0.0;pitch= -0.27;}
    if shot==6{eyeX=17.6;eyeZ= -5.42;eyeY=3.85;yaw=0.18;pitch=0.0;}
    if shot==17 || option("GOOSE_BATH\0",0)!=0{eyeX=48.2;eyeZ= -6.73;feet=0.0;eyeY=1.72;yaw=1.134;pitch= -0.063;}
    if shot==18{eyeX=59.0;eyeZ=4.0;feet= -3.32;eyeY= -1.60;yaw=1.49;pitch=0.08;}
    if shot==19{eyeX=50.79;eyeZ= -4.43;eyeY=1.81;yaw=1.36;pitch=0.077;}
    if shot==20{eyeX=32.4;eyeZ= -10.0;eyeY=1.72;yaw=1.11;pitch=0.083;}
    if shot==21{eyeX=83.2;eyeZ= -6.3;eyeY=1.72;yaw=1.16;pitch=0.319;}
    if shot==22{eyeX=49.3;eyeZ= -6.2;eyeY=1.62;yaw=1.04;pitch=0.026;}
    if shot==23{eyeX=59.6;eyeZ=0.44;eyeY=0.46;yaw= -1.623;pitch= -0.084;}
    if shot==26 || option("GOOSE_GARDEN\0",0)==1{eyeX=64.0;eyeY=1.72;feet=0.0;eyeZ=22.2;yaw=0.0;pitch=0.149;}
    if shot==27{eyeX=54.9;eyeZ=27.8;eyeY=1.72;yaw=0.81;pitch=0.046;}
    if shot==28{eyeX=64.0;eyeZ=33.2;eyeY=1.72;yaw=0.0;pitch=0.816;}
    if shot==29{eyeX=54.1;eyeZ=29.2;eyeY=1.44;yaw= -0.51;pitch=0.133;}
    if shot==30{eyeX=60.3;eyeZ=28.74;eyeY=1.72;yaw= -0.105;pitch=0.038;}
    if shot==31{eyeX=60.16;eyeZ=33.57;eyeY=1.77;yaw=0.1;pitch= -0.024;}
    if shot==34 || option("GOOSE_RING\0",0)!=0{eyeX=64.0;eyeZ= -29.4;feet=0.0;eyeY=1.72;yaw=3.141592654;pitch=0.043;}
    if shot==35{eyeX=67.49;eyeZ= -34.42;eyeY=1.82;yaw=3.47;pitch= -0.15;}
    if shot==36{eyeX=71.52;eyeZ= -39.71;eyeY=1.63;yaw=1.69;pitch=0.059;}
    if shot==37{eyeX=61.27;eyeZ= -38.2;eyeY=0.87;yaw=2.62;pitch= -0.196;}
    if shot==38{eyeX=17.04;eyeY=1.72;eyeZ= -8.13;yaw= -1.57;pitch=0.18;}
    if shot>=39 && shot<=44{
        doorSounds=false;
        let door=doors[..][shot-39];var d:f64=6.37;if shot==42{d=4.73;}
        eyeX=door.x-door.s*d;eyeZ=door.z+door.c*d;eyeY=1.72;feet=0.0;
        yaw=atan2(door.s,-door.c);pitch=atan2(door.h*0.622-eyeY,d);
        if shot==39{eyeX=door.x+d;yaw= -1.570796327;}
        if shot==43{eyeZ=door.z-d;yaw=0.0;}
        let steps=option("GOOSE_GATE_MS\0",0)/8;var i:i64=0;
        if shot==40{eyeZ= -12.06;pitch=0.382;}
        if shot==42{eyeX=35.0;yaw= -1.570796327;pitch=0.029;}
        if shot==43{pitch=0.281;}
        while i<steps{driveDoors(0.008);i+=1;}doorSounds=true;
    }
    if shot==32{eyeX=64.0;eyeZ=37.0;eyeY=1.77;yaw=0.0;pitch=1.445;}
    if shot==33{eyeX=64.0;eyeZ=25.96;eyeY=1.77;yaw=0.0;pitch=0.636;}
    if shot>=45 && shot<=52 || forestCamera!=0{
        eyeX=64.0;eyeZ=91.0;yaw=0.0;pitch=0.029;
        if shot==46{eyeX=65.7;eyeZ=100.1;yaw= -0.158;pitch=0.174;}
        if shot==47{eyeZ=53.92;pitch=0.24;}
        if shot==48{eyeX=23.18;eyeZ=286.7;pitch=0.035;}
        if shot==52{let trunk=plantPosition(2,32);eyeX=trunk.x;eyeZ=trunk.z-1.83;yaw=0.07;pitch=0.154;}
        if shot==49{eyeX=64.0;eyeZ=99.0;yaw=0.0;pitch= -0.36;}
        feet=groundHeight(eyeX,eyeZ);eyeY=feet+1.72;
    }
    seasonOverride=option("GOOSE_SEASON_MS\0",-1);
    thermalPreview=option("GOOSE_THAW\0",0);
    if shot==50{eyeX=64.0;eyeZ=92.7;yaw=0.12;pitch= -0.305;feet=groundHeight(eyeX,eyeZ);eyeY=feet+1.72;}
    if shot==51{forcedRain=true;eyeX=64.0;eyeZ=92.7;yaw=0.12;pitch= -0.153;feet=groundHeight(eyeX,eyeZ);eyeY=feet+1.72;}
    let fixedSky=option("GOOSE_SKY_MS\0",-1);
    stageLimit=option("GOOSE_LIGHTS\0",0);
    if stageLimit!=0 && stageLimit!=32 && stageLimit!=64 && stageLimit!=128 && stageLimit!=256{finish(190);}
    if option("GOOSE_GARDEN\0",0)==2{eyeX=60.16;eyeZ=33.57;eyeY=1.72;feet=0.0;yaw=0.1;pitch= -0.024;}
    if shot==25{eyeX=58.0;eyeZ=4.0;eyeY=0.64;yaw=0.0;pitch= -0.316;disturb(58.0,6.32,0.26);}
    if shot==24{eyeX=61.81;eyeZ=7.6;eyeY=0.32;yaw=0.0;pitch= -0.037;}
    if shot==16{floorCheck=option("GOOSE_DECK\0",1);floorMarker=option("GOOSE_MARKER\0",0)!=0;floorCamera(floorCheck);}
    if shot==7{eyeX=7.8;eyeZ=25.3;eyeY=5.32;yaw= -0.42;pitch=0.04;}
    if shot==8{eyeX= -12.1;eyeZ= -37.2;eyeY=2.63;yaw=1.28;pitch=0.12;}
    let preview=option("GOOSE_WEAPON\0",0);
    if bench!=0 && preview>0 && preview<=5{let id=preview-1;unlocked[id]=true;magazines[id]=capacity(id);stocks[id]=refillCount(id);selectWeapon(id);switchTime=0.0;}
    if shot==10{eyeX=0.0;eyeZ= -18.52;eyeY=5.32;yaw=3.14159265;pitch=0.0;}
    if shot==11{eyeX=0.0;eyeZ=4.8;eyeY=6.4;pitch=0.146;}
    if shot==12{eyeX=0.0;eyeZ= -20.83;eyeY=5.32;pitch=0.18;}
    if shot==13{eyeX=0.0;eyeZ= -30.0;eyeY=7.67;yaw=3.14159265;pitch=0.14;}
    if shot==14{eyeX=0.0;eyeZ=30.0;eyeY=7.32;pitch=0.065;}
    startReentry();
    let witness=option("GOOSE_ORACLE\0",0);
    if bench>0 && witness>0 && witness<=7{
        let p=oracleSpot(witness-1,0);eyeX=p.x;eyeZ=p.z-1.96;feet=p.y;eyeY=feet+1.72;yaw=0.0;pitch=0.063;
        active=true;page=0;bossLive=false;waveNo=0;if !oracleKey(41) || speaker!=witness-1{finish(208);}
    }
    var start=now();var prev=start;var last=start;
    var n:i64=0;var interval:i64=0;
    var apex:f64=0.0;var ambient:f64=0.0;var roar:f64=0.65;var wing:f64=0.3;var bubble:f64=0.1;
    let emptyBath=shot>=17 && shot<=38 && option("GOOSE_EMPTY_BATH\0",0)!=0;
    if shot>=17 && shot<=57{
        if shot==49{updateWeather(0.0);pressGround(64.0,103.0,1.0);}
        if shot==47{doorSounds=false;var open:i64=0;while open<224{driveDoors(0.008);open+=1;}doorSounds=true;}
        if shot>=34 && shot<=37{
            var j:i64=0;while j<180{rainSamples(64.0,0.209,-41.0,(j as f64)*0.024,0.024,false);advanceFilm(0.024,0.13);j+=1;}
        }
        if shot==51{
            updateWeather(0.0);var j:i64=0;
            while j<52{advanceWater(0.0039,0.00051,9.0);j+=1;}restoreView(eyeX,eyeZ);
        }
        let previewSteps=option("GOOSE_BATH_TICK\0",0);var tick:i64=0;
        while tick<previewSteps{updateWeather(ambient);herdStep(0.008);visitorTick(0.008);waterTick(0.008,eyeX,eyeZ,feet);ambient+=0.008;tick+=1;}
    }
    while running {
        let previousFilm=film;let prepared=arrivalReady;
        let clock=now();
        mark(0);
        var delta=minf(0.08,clock-prev);prev=clock;
        if sequence{delta=1.0/60.0;}
        if batch==0{queueMotion();input();if !running{break;}}
        if rebuild{stopGraphics();startGraphics();prev=now();continue;}
        ambient+=delta;roar-=delta;wing-=delta;bubble-=delta;
        if film==0 && (bossLive || !active) && roar<=0.0{soundAt(8,actors[0].x,2.1,actors[0].z,2.1);roar=6.9;}
        if film==0 && (bossLive || !active) && wing<=0.0{soundAt(7,actors[0].x,1.8,actors[0].z,2.6);wing=1.5;}
        if film==0 && bubble<=0.0{soundAt(11,3.55*cos(ambient*2.7),0.0,eyeZ+sin(ambient)*3.0,0.28);bubble=0.47+0.19*sin(ambient*3.0);}
        if film!=0{filmCamera();}else if !active && page!=0{
            rotS=0.0;rotC=1.0;armSpan=1.0;state=0;
            yaw= -0.366+0.038*sin(ambient*0.23);pitch=0.073;
            eyeX= -0.12+0.1*cos(ambient*0.21);eyeZ= -6.13;eyeY=1.72+sin(ambient*0.31)*0.09;
            animate(ambient);
        }else if page==0 && speaker<0{
            if replay{recordedInput();}
            if walking{walkToFinal();}
            if traverse{traverseFrame(n);}
            var remaining=delta;
            while remaining>0.0 && page==0{
                let dt=minf(remaining,0.008);
                matchTime+=dt;
                if shot>=2 && shot<=8{animate(matchTime);}
                if shot==0 || shot==9{combat(dt);}
                remaining-=dt;
            }
        }
        var tension:f64=0.12;
        if page==0 && !exploring(){tension=0.39+0.43*(1.0-(bossHP as f64)/60.0)+maxf(0.0,cooldown);}
        intensity+=(tension-intensity)*delta*3.0;
        var environmentTime=matchTime;if shot!=0{environmentTime=ambient;}
        updateWeather(environmentTime);if reentryMode==0{runWeather(environmentTime);}else{returnWeather(n);}
        stormTick(environmentTime);prepareShow(ambient);
        if forestCamera==2 && bench>0{eyeX=64.0;eyeZ=86.0;eyeY=15.4;yaw=0.0;pitch= -0.293;}
        mark(1);
        if blinkPreview>=0 && visitorReady{visitors[0].blink=clamp((blinkPreview as f64)*0.01,0.0,1.0);}
        if (film==0 || arrivalShot()) && !emptyBath{startVisitors();}
        if sequence{submitMix(800);}else{audioTick();}
        mark(2);
        solarTime=ambient;if fixedSky>=0{solarTime=(fixedSky as f64)*0.001;}
        floatAt(matrix+76,solarTime);
        beginSkinFrame();
        exposeSparks=false;
        if volumeProbe>0{eyeX=0.0;eyeY=120.0;eyeZ=0.0;yaw=0.0;pitch=0.0;}
        if motionAA{eyeX= -0.125*(n as f64)*4.0/(1.48*(height as f64));}
        camera();
        if volumeProbe>0{volumeWall(volumeProbe);}
        else if film!=0 && !arrivalReady{storyWorld();subtitles();}
        else{
            var viewTime=ambient;if arrivalReady && filmPreview{viewTime=filmTime;}
            updateEmitter();effects(viewTime);gardenWorld(viewTime);ringWorld(viewTime);drawPortals(viewTime);forestWorld(viewTime);
            if !emptyBath{drawVisitors();}
            drawOracles(viewTime);if shot!=3 || option("GOOSE_SHOT_EMBERS\0",1)!=0{drawSparks();}movingEnd=countV;outdoorSky();detonation(viewTime);
            if arrivalReady{weapon(viewTime);subtitles();}else if inspectPass!=10{interface(viewTime);}
        }
        floatAt(matrix+124,curtain);if submerged(){floatAt(matrix+124,-1.0);}
        if shot==23 && option("GOOSE_VOLUME_CHECK\0",0)==9{flame(53.8,0.04,1.67,0.58,2.1,0.17);}
        waterMesh(ambient);if film==0 || arrivalReady{runoffMesh(ambient);droplets();}flushFire();if volumeProbe>0{volumeSample(volumeProbe);}
        gasEnd=countV;beamVolumes();beamEnd=countV;sparkExposure();
        if film==0 && eyeZ>60.0{snowVolume(ambient);downpour(ambient);}joinGeometry();mark(4);draw();mark(5);
        apex=maxf(apex,feet);
        if n==1 || clock-last>=0.5 {
            fpsValue=((interval as f64)/(clock-last)) as i64;frameTenths=((clock-last)*10000.0/(interval as f64)) as i64;
            last=clock;interval=0;
        }
        present();completeMix();readMouth(delta);
        if motionAA{measureEdgeMotion(volumeProbe,n);}
        mark(6);
        if sequence && batch!=0 && n==grabFrame{capture("build/replay.bmp\0");}
        if sequence && n==29 {logNum("Warmup vertices %ld\n\0",countV);}
        if (shot!=0 && shot!=9 && n==poseFrame) || (shot==9 && n==88){
            running=false;
            if shot>=17 && shot<=57{capture("screenshots/baths.bmp\0");}
            if shot==1{capture("screenshots/menu.bmp\0");}
            if shot==2{capture("screenshots/battle.bmp\0");}
            if volumeProbe==53 && inspectPass==9{verifyVaneTranslation();}
            if volumeProbe==10 && inspectPass==19{verifyReceiverStrip();}
            if volumeProbe>=11 && volumeProbe<=15 && inspectPass==12{verifyPaneLight(volumeProbe);}
            if ((volumeProbe>=17 && volumeProbe<=21) || (volumeProbe>=46 && volumeProbe<=52)) && inspectPass==13{verifyPaneCamera(volumeProbe);}
            if volumeProbe>=22 && volumeProbe<=26 && inspectPass==12{verifyShadowContact(volumeProbe);}
            if volumeProbe>=27 && volumeProbe<=29 && inspectPass==13{verifyMirrorContact(volumeProbe);}
            if volumeProbe>=54 && volumeProbe<=60 && inspectPass==22{verifyDepthStrip(volumeProbe);}
            if volumeProbe>=30 && volumeProbe<=33 && (inspectPass==22 || inspectPass==24){verifyDepthStrip(volumeProbe);}
            if inspectPass==25 && ((volumeProbe>=30 && volumeProbe<=33) || (volumeProbe>=39 && volumeProbe<=41)){verifyAxialEdge(volumeProbe);}
            if volumeProbe>=34 && volumeProbe<=38 && inspectPass==23{verifyAreaLight(volumeProbe);}
            if shot==3{capture("screenshots/warden.bmp\0");}
            if shot==4{capture("screenshots/gallery3.bmp\0");}
            if shot==5{capture("screenshots/turbine.bmp\0");}
            if shot==6{capture("screenshots/prism.bmp\0");}
            if shot==7{capture("screenshots/exhaust.bmp\0");}
            if shot==8{capture("screenshots/coolant.bmp\0");}
            if shot==9{capture("screenshots/flock.bmp\0");}
            if shot==15{capture("screenshots/story.bmp\0");}
            if shot==16{capture("build/deck.bmp\0");}
            if shot>=10 && shot<=14{capture("screenshots/stencil.bmp\0");}
        }
        var cap=capValue();
        if !direct && settings[2]==1 && (cap==0 || cap>60){cap=60;}
        if cap>0{
            let wait=1.0/(cap as f64)-(now()-clock);
            if wait>0.0{usleep((wait*1000000.0) as i32);}
        }
        n+=1;interval+=1;
        if n==30{drainFrames();start=now();if profiling{startTimer();start=lastStamp;}}
        if profiling && n>30{
            let before=lastStamp;tickTimer();
            if previousFilm==1 && (film==0 || (!prepared && arrivalReady)){
                logNum("Opening transition sample %ld\0",timedFrames);logNum(" film %ld\0",film);
                logNum(" interval us %ld\0",((lastStamp-before)*1000000.0) as i64);
                logNum(" simulation us %ld\0",(latest[1]*1000000.0) as i64);
                logNum(" geometry us %ld\n\0",((latest[3]+latest[4])*1000000.0) as i64);
            }
            if reentryMode!=0{
                let offset=n-1-crossingFrame;
                if crossingFrame<0{restoredIntervals[0]=restoredIntervals[1];restoredIntervals[1]=lastStamp-before;}
                else if offset<6{restoredIntervals[offset+2]=lastStamp-before;}
            }
        }
        if bench>0 && n>=bench+30{running=false;}
    }
    drainFrames();
    let timedEnd=now();
    if auditGround{verifyRootHeights();}
    if auditArmor{verifyArmor(ambient);}
    if option("GOOSE_CAPTURE_LAST\0",0)!=0 && !direct{
        let saved=pixelMap;if overlap{pixelMap+=(1-slot)*pixelStride;}capture("build/last.bmp\0");pixelMap=saved;
    }
    if n>30{
        if reentryMode!=0{reportReentry();}
        if profiling{logNum("Final drain us %ld\n\0",((timedEnd-lastStamp)*1000000.0) as i64);}
        let seconds=timedEnd-start;
        logNum("Motion events %ld\n\0",inputEvents);
        if sequence{puts(cs("Fixed simulation 60 Hz\0"));}
        logNum("Quality %ld\n\0",settings[3]);
        logNum("Hares drawn %ld\n\0",drawnHares);logNum("Hare centers in frustum %ld\n\0",inViewHares);
        if forcedStorm{puts(cs("Storm override active\0"));}
        waitWater();logNum("Regional water litres %ld\n\0",(storedWater()*1000.0) as i64);logNum("Window rebuilds %ld\n\0",runoffViews);
        logNum("Water steps %ld\n\0",waterSteps);logNum("Flood peak mm %ld\n\0",(floodPeak*1000.0) as i64);logNum("Wet cells %ld\n\0",wetCells);logNum("Lightning events %ld\n\0",flashes);
        logNum("Temperature milli C %ld\n\0",(temperature*1000.0) as i64);logNum("Liquid x1000 %ld\n\0",(climate.water*1000.0) as i64);logNum("Ice x1000 %ld\n\0",(climate.ice*1000.0) as i64);
        logNum("Snow coverage x1000 %ld\n\0",(snowDepth*1000.0) as i64);logNum("Hare bind vertices %ld\n\0",restCount[21]);
        logNum("Forest trees %ld\n\0",visibleTrees);logNum("Heavy landings %ld\n\0",landingCount);
        logNum("Peak projectors %ld\n\0",peakLights);logNum("Fluid impacts %ld\n\0",fluidContacts);
        logNum("Marchers %ld\n\0",marching);
        if rayMode!=0{
            logNum("BLAS calls saved %ld\n\0",savedBuildCalls);
            logNum("Dynamic BLAS builds %ld\n\0",rebuilds);logNum("Dynamic BLAS refits %ld\n\0",refits);
            logNum("Opaque dynamic submissions %ld\n\0",opaqueSubmissions);
            logNum("Opaque dynamic triangles %ld\n\0",opaqueTriangles);
            if wallTest{logNum("Static lamp rectangles %ld\n\0",wallCount);logNum("Lamp wall frames %ld\n\0",wallFrames);}
            if wallTest{logNum("Lamp wall searches %ld\n\0",wallSearches);logNum("Lamp wall scores %ld\n\0",wallCandidates);}
            if lampTests>0{
                logNum("Rigid pane poses %ld\n\0",panePoses);
                logNum("Static pane bounds %ld\n\0",fixedBounds);
                logNum("Positive lamp clearance frames %ld\n\0",clearFrames);
                logNum("Mean lamp clearance mm %ld\n\0",(1000.0*clearTotal/(lampTests as f64)) as i64);
            }
            logNum("Variable suffix builds %ld\n\0",suffixBuilds);
            logNum("Early pose rebuilds %ld\n\0",poseRebuilds);
        }
        logNum("Static solar vertices skipped %ld\n\0",culledCasters);
        logNum("Solar vertices skipped %ld\n\0",shadowSkipped);logNum("Camera vertices skipped %ld\n\0",cameraSkipped);
        logNum("Tangent plume caps %ld\n\0",plumeCaps);
        logNum("Vane batch vertices %ld\n\0",vaneVertices);
        logNum("Coat-free batch vertices %ld\n\0",plainVertices);
        logNum("Reused pose vertices %ld\n\0",reusedVertices);
        logNum("Reused hit records %ld\n\0",reusedHits);
        logNum("Scene transfer ranges %ld\n\0",sceneRanges);logNum("Scene copy commands %ld\n\0",sceneCopies);
        logNum("Skin dispatches %ld\n\0",skinCalls);logNum("Skin dispatches merged %ld\n\0",groupedJobs);logNum("Max skin rows %ld\n\0",peakRows);
        if stridedSkin{logNum("Skin rows with gaps %ld\n\0",spacedRows);}
        logNum("Eye material frames %ld\n\0",eyeFrames);logNum("Base material frames %ld\n\0",baseFrames);
        if fabricJobs>0{logNum("Parallel fabric jobs %ld\n\0",fabricJobs);}
        logNum("Peak GPU skeletons %ld\n\0",peakSkinJobs);logNum("Skinned vertices %ld\n\0",skinnedVertices);
        logNum("Final vertices %ld\n\0",countV);
        logNum("Drawn detail pages %ld\n\0",residentCount);logNum("Fine detail pages %ld\n\0",finePages);logNum("Page uploads %ld\n\0",pageUploads);
        logNum("Width %ld\n\0",width);logNum("Height %ld\n\0",height);logNum("Frames %ld\n\0",n-30);
        logNum("Elapsed us %ld\n\0",(seconds*1000000.0) as i64);
        logNum("FPS x100 %ld\n\0",((n-30) as f64*100.0/seconds) as i64);
        logNum("Frame us %ld\n\0",(seconds*1000000.0/((n-30) as f64)) as i64);
        logNum("Shots fired %ld\n\0",projectilesFired);logNum("Active weapon %ld\n\0",equipped+1);logNum("Armor absorbed %ld\n\0",armorBlocks);logNum("Warden HP %ld\n\0",bossHP);
        if exploring(){puts(cs("Exploration active\0"));}
        logNum("Pelicans killed %ld\n\0",killed);logNum("Pelican bites %ld\n\0",bites);logNum("Wave %ld\n\0",waveNo);
        logNum("Boss attacks %ld\n\0",attackCount);logNum("Damage events %ld\n\0",hurtCount);logNum("Player health %ld\n\0",health);logNum("Phase %ld\n\0",phase);
        logNum("Hits %ld\n\0",hits);logNum("Max feet mm %ld\n\0",(apex*1000.0) as i64);
        logNum("End X mm %ld\n\0",(eyeX*1000.0) as i64);
        logNum("End Z mm %ld\n\0",(eyeZ*1000.0) as i64);logNum("Yaw mrad %ld\n\0",(yaw*1000.0) as i64);
        if profiling{reportMetrics();packetStats();memoryReport();}
    }
    saveGame();stopGraphics();closeHydrology();stopRigs();stopGeometry();stopWorker();closeSound();logNum("Narrated cues %ld\n\0",spoken);finish(0);
}
