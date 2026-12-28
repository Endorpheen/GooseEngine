// Look along two deck edges and down at the central upper bridge.
var floorCheck:i64=0;
var floorMarker:bool=false;
fn floorCamera(id:i64){
    if id==1{eyeX= -0.5;eyeZ= -21.7;eyeY=5.32;yaw=0.0;pitch= -0.54;}
    if id==2{eyeX=26.3;eyeZ= -7.84;eyeY=5.32;yaw= -1.570796;pitch= -0.68;}
    if id==3{eyeX=0.0;eyeZ=35.55;eyeY=7.72;yaw=3.14159265;pitch= -0.91;}
    if id==4{eyeX=16.48;eyeZ= -19.94;eyeY=5.32;yaw= -1.31;pitch= -0.76;}
    if id==5{eyeX= -7.88;eyeZ= -21.71;eyeY=5.32;yaw=0.0;pitch= -0.5;}
    if id==6{eyeX= -8.13;eyeZ=33.89;eyeY=7.72;yaw= -1.51;pitch= -0.68;}
}
fn markerGeometry(){
    if !floorMarker{return;}
    material(4.0,0.02,4.0,0.0);
    if floorCheck==1{box(-0.5,2.4,-19.35,6.6,0.26,1.71);}
    if floorCheck==2{box(26.0,2.4,-7.84,2.7,0.26,6.0);}
    if floorCheck==3{box(0.0,5.0,34.2,6.0,0.26,2.3);}
    if floorCheck==4{box(14.9,2.6,-19.99,4.3,0.26,3.8);}
    if floorCheck==5{box(-7.88,3.54,-17.5,5.6,0.10,0.05);}
    if floorCheck==6{box(-10.92,5.91,33.89,0.05,0.155,4.0);}
}

// Single-volume capture. The camera looks at a wall inside the proxy box.
// At stage 2 the centre ray misses the visible portion of the ellipsoid.
fn volumeWall(stage:i64){
    countV=staticCount;plumeCount=0;setEmitter(0.0,121.0,0.5,0.0);
    if stage>=11 && stage<=16{
        // All test panes lie behind the eye, between the receiver and lamp.
        setEmitter(0.0,120.0,-2.0,3.8);
        material(0.47,0.47,0.47,0.095);
        face(-5.0,117.0,2.06,10.0,0.0,0.0,0.0,6.0,0.0,1.0);
        if stage==16{
            surfaceMode= -3.0;material(0.48,0.77,0.93,0.026);
            face(-0.88,119.48,-0.5,1.76,0.0,0.0,0.0,1.04,0.0,1.0);
            face(0.0,119.66,-1.0,0.58,0.0,0.0,0.0,0.68,0.0,1.0);
            standardSurface();iron();
            face(-0.023,119.55,-0.8,0.046,0.0,0.0,0.0,0.90,0.0,1.0);
            face(-0.71,119.98,-0.8,1.42,0.0,0.0,0.0,0.04,0.0,1.0);
        }else if stage>=12{
            surfaceMode= -3.0;material(0.48,0.77,0.93,0.026);
            face(-3.0,117.0,-0.5,6.0,0.0,0.0,0.0,6.0,0.0,1.0);
            var z= -1.0;if stage==15{z= -2.6;}
            if stage==14{iron();standardSurface();}
            if stage>=13{face(-3.0,117.0,z,6.0,0.0,0.0,0.0,6.0,0.0,1.0);}
            standardSurface();
        }
        movingEnd=countV;return;
    }
    if stage==10{
        // Same depth and normal. Only the center material rejects transport.
        // The middle eighth occupies columns 560 through 719 at 1280.
        let half=2.06*(width as f64)/(height as f64)/1.48*0.125;
        material(0.84,0.81,0.78,0.46);
        face(-5.0,117.0,2.06,5.0-half,0.0,0.0,0.0,6.0,0.0,1.0);
        face(half,117.0,2.06,5.0-half,0.0,0.0,0.0,6.0,0.0,1.0);
        luminous(0.0,0.0,0.0);
        face(-half,117.0,2.06,2.0*half,0.0,0.0,0.0,6.0,0.0,1.0);
        standardSurface();movingEnd=countV;return;
    }
    material(0.15,0.15,0.15,0.0);
    if stage==7 || stage==8{
        // The entire flame lies behind the camera. Only a reflected ray
        // can reach it. Stage 8 inserts a solid blocker behind the eye.
        flame(0.0,119.22,-1.46,0.53,1.76,0.18);
        if stage==8{face(-5.0,117.0,-0.36,10.0,0.0,0.0,0.0,6.0,0.0,1.0);}
        material(0.69,0.67,0.62,0.59);
    }
    face(-5.0,117.0,2.06,10.0,0.0,0.0,0.0,6.0,0.0,1.0);
    if stage==5 || stage==6{
        // A high-contrast background and an opaque foreground strip.
        luminous(0.54,0.67,0.81);
        var k:i64= -18;while k<=18{
            face((k as f64)*0.064,119.0,2.05,0.018,0.0,0.0,0.0,2.0,0.0,1.0);
            k+=1;
        }
        luminous(0.12,0.041,0.032);
        face(-0.041,119.0,0.85,0.082,0.0,0.0,0.0,2.0,0.0,1.0);
        standardSurface();
    }
    movingEnd=countV;
}
fn volumeSample(stage:i64){
    if stage==2{emitFlame(0.47,119.65,3.1,1.0,2.0,0.0,false);}
    if stage==3{emitFlame(0.47,119.65,2.36,1.0,2.0,0.0,false);}
    if stage==4{emitFlame(0.0,119.65,0.0,1.0,2.0,0.0,false);}
    if stage==5{emitFlame(0.0,119.45,1.5,0.39,1.08,0.09,false);}
    if stage==6{emitFlame(0.0,119.45,1.5,0.39,1.08,0.09,true);}
}
// Read the diagnostic RGB bytes after the capture fence. Check positive
// controls on both sides so a blank transport attachment cannot pass.
fn verifyReceiverStrip(){
    if width!=1280 || height!=720 || rayMode<2{return;}
    var row:u32[184];var leaks:i64=0;var dark:i64=0;var y:i64=0;
    while y<height{
        memcpy(unsafe_c_bits(unsafe_c_address<c_ptr<u32>>(row[0])) as i64,pixelMap+4*(y*width+548),736);
        var x:i64=0;while x<184{
            let litPixel=((row[..][x] as i64)&16777215)!=0;
            if x<12 || x>=172{if !litPixel{dark+=1;}}
            else if litPixel{leaks+=1;}
            x+=1;
        }
        y+=1;
    }
    logNum("Panel leakage pixels %ld\n\0",leaks);
    logNum("Dark metal control pixels %ld\n\0",dark);
    if dark!=0 || (receiverFilter && leaks!=0){finish(239);}
}
fn verifyPaneLight(stage:i64){
    if rayMode==0{return;}
    // At normal incidence each interface transmits 1-F0 with IOR 1.48.
    let f=(1.48-1.0)/(1.48+1.0);let pass=1.0-f*f;
    var pixel:u32[1];
    memcpy(unsafe_c_bits(unsafe_c_address<c_ptr<u32>>(pixel[0])) as i64,pixelMap+4*((height/2)*width+width/2),4);
    let rgb=pixel[..][0] as i64;
    logNum("Lamp visibility RGB %ld\0",(rgb>>16)&255);
    logNum(" %ld\0",(rgb>>8)&255);logNum(" %ld\n\0",rgb&255);
    var i:i64=0;while i<3{
        var tint=0.48;if i==1{tint=0.77;}if i==2{tint=0.93;}
        var expected=pass*tint;
        if stage==13{expected*=expected;}
        if stage==14 || !glassShadows{expected=0.0;}
        if stage==11{expected=1.0;}
        let value=(rgb>>(16-8*i))&255;
        if absf((value as f64)-255.0*expected)>1.0{finish(239);}
        i+=1;
    }
}
