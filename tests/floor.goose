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
    if stage==53{vaneTranslationFixture();movingEnd=countV;return;}
    if stage>=54 && stage<=60{
        // Coplanar bands with opposed projected normals, then a matched control.
        var span=1.0;if stage==55{span=4.0;}if stage==56{span=32.0;}
        let edge=4.0*span/(1.48*(height as f64));
        material(0.0,1.0,0.0,0.37);
        face(-7.0,116.0,2.0,7.0,0.0,0.0,0.0,8.0,0.0,1.0);
        face(edge,116.0,2.0,7.0,0.0,0.0,0.0,8.0,0.0,1.0);
        var guide= -0.37;if stage==57{guide=0.37;}
        if stage==58{guide=0.12;}if stage==59{guide= -0.0675;}if stage==60{guide= -0.14;}
        material(1.0,0.0,0.0,guide);face(0.0,116.0,2.0,edge,0.0,0.0,0.0,8.0,0.0,1.0);
        movingEnd=countV;return;
    }
    if stage>=34 && stage<=38{
        material(0.65,0.65,0.65,0.0);face(-6.0,116.0,2.0,12.0,0.0,0.0,0.0,8.0,0.0,1.0);
        var sign:f64=1.0;if stage==37{sign= -1.0;}
        setAreaLight(joint(0.0,120.0,-1.0),joint(1.0,0.0,0.0),joint(0.0,sign,0.0),joint(4.0,2.0,1.0));
        if stage==35 || stage==36 || stage==38{
            var w:f64=4.0;if stage==35{w=2.0;}
            iron();if stage==38{surfaceMode= -3.0;material(0.48,0.77,0.93,0.026);}
            face(-2.0,118.0,-0.5,w,0.0,0.0,0.0,4.0,0.0,1.0);standardSurface();
        }
        movingEnd=countV;return;
    }
    if stage>=42 && stage<=45{
        let slope=testSlope(stage);
        material(0.0,1.0,0.0,0.0);face(-7.0,116.0,2.6,14.0,0.0,0.0,0.0,8.0,0.0,1.0);
        material(1.0,0.0,0.0,0.0);face(-3.0*slope,117.0,2.0,6.0,0.0,0.0,6.0*slope,6.0,0.0,1.0);
        movingEnd=countV;return;
    }
    if stage>=39 && stage<=41{
        material(0.0,1.0,0.0,0.0);face(-7.0,116.0,2.6,14.0,0.0,0.0,0.0,8.0,0.0,1.0);
        let pixel=4.0/(1.48*(height as f64));material(1.0,0.0,0.0,0.0);
        if stage==39{face(-0.75,117.0,2.0,6.0,0.0,0.0,1.5,6.0,0.0,1.0);}
        if stage==40{face(-6.0,120.0,2.0,12.0,0.0,0.0,0.0,pixel,0.0,1.0);}
        if stage==41{face(-3.0,117.0,2.0,pixel,0.0,0.0,6.0,6.0,0.0,1.0);}
        movingEnd=countV;return;
    }
    if stage>=30 && stage<=33{
        var back=2.6;if stage==33{back=2.0;}
        material(0.0,1.0,0.0,0.0);face(-7.0,116.0,back,14.0,0.0,0.0,0.0,8.0,0.0,1.0);
        let pixel=4.0/(1.48*(height as f64));
        var span=1.0;if stage==31{span=4.0;}if stage==32{span=32.0;}
        material(1.0,0.0,0.0,0.0);face(0.0,117.0,2.0,span*pixel,0.0,0.0,0.0,6.0,0.0,1.0);
        movingEnd=countV;return;
    }
    if stage>=27 && stage<=29{
        // A polished 45 degree plane redirects the center ray toward +X.
        material(0.84,0.81,0.78,0.66);
        face(-1.0,119.0,1.0,2.0,0.0,2.0,0.0,2.0,0.0,1.0);
        luminous(0.0,0.8,0.0);
        face(0.30,119.5,1.71,0.0,0.0,0.58,0.0,1.0,0.0,1.0);
        if stage!=27{
            var x=0.006;if stage==29{x=0.064;}
            luminous(0.9,0.0,0.0);
            face(x,119.85,1.88,0.0,0.0,0.24,0.0,0.30,0.0,1.0);
        }
        standardSurface();movingEnd=countV;return;
    }
    if stage>=22 && stage<=26{
        material(0.46,0.42,0.37,0.095);
        face(-5.0,117.0,2.0,10.0,0.0,0.0,0.0,6.0,0.0,1.0);
        setEmitter(3.0,120.0,1.94,8.0);
        if stage==23{
            // A grazing segment crosses x=0.2 at 4 mm from the receiver.
            iron();face(0.15,119.58,1.996,0.10,0.0,0.0,0.0,0.84,0.0,1.0);
        }
        if stage>=24{
            setEmitter(0.0,120.0,-2.0,4.0);
            var z= -1.98;if stage==25{z= -2.02;}
            iron();
            if stage==26{surfaceMode= -3.0;material(0.48,0.77,0.93,0.026);}
            face(-0.006,119.997,z,0.012,0.0,0.0,0.0,0.006,0.0,1.0);
            standardSurface();
        }
        movingEnd=countV;return;
    }
    if (stage>=17 && stage<=21) || (stage>=46 && stage<=52){
        // Red is behind the camera and green is beyond the sheet stack.
        luminous(0.9,0.0,0.0);face(-9.0,114.0,-1.0,18.0,0.0,0.0,0.0,12.0,0.0,1.0);
        luminous(0.0,0.6,0.0);face(-9.0,114.0,4.0,18.0,0.0,0.0,0.0,12.0,0.0,1.0);
        var layers:i64=1;if stage==18{layers=2;}if stage==19 || stage==51{layers=8;}
        var row:i64=0;while row<layers{
            surfaceMode= -3.0;material(1.0,1.0,1.0,0.026);
            if stage==20{material(0.87,0.56,0.23,0.026);}
            face(-6.0,116.0,1.3+0.27*(row as f64),12.0,0.0,0.0,0.0,8.0,0.0,1.0);
            row+=1;
        }
        if stage>=46 && stage<=49{
            var gap=0.0007;if stage==47{gap=0.006;}if stage==48{gap=0.00004;}if stage==49{gap=0.000004;}
            surfaceMode= -3.0;material(1.0,1.0,1.0,0.026);
            face(-6.0,116.0,1.326+gap,12.0,0.0,0.0,0.0,8.0,0.0,1.0);standardSurface();
        }
        if stage>=50 && stage<=52{
            var target=1.32604;if stage==51{target+=7.0*0.27;}if stage==52{target=1.32596;}
            luminous(0.0,0.0,0.85);face(-6.0,116.0,target,12.0,0.0,0.0,0.0,8.0,0.0,1.0);
        }
        if stage==21{
            luminous(0.0,0.0,0.85);
            face(-0.88,118.0,2.1,1.76,0.0,0.0,0.0,4.0,0.0,1.0);
        }
        standardSurface();movingEnd=countV;return;
    }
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
fn verifyShadowContact(stage:i64){
    if rayMode==0 || width!=1280 || height!=720{return;}
    var row:u32[1280];var total:i64=0;var span:i64=0;var center:i64=0;var y:i64=0;
    while y<height{
        memcpy(unsafe_c_bits(unsafe_c_address<c_ptr<u32>>(row[0])) as i64,pixelMap+4*y*width,5120);
        var x:i64=0;while x<width{
            let rgb=(row[..][x] as i64)&16777215;
            if rgb!=16777215{total+=1;if y==360{span+=1;}}
            if y==360 && x==640{center=rgb;}
            x+=1;
        }
        y+=1;
    }
    logNum("Attenuated pixels %ld\n\0",total);logNum("Center row width %ld\n\0",span);
    if stage==22 || stage==25{if total!=0{finish(239);}return;}
    if !contactSegments{return;}
    // Similar triangles project the blocker onto the wall at two metres.
    var expected=0.012*4.0/0.02;
    if stage==23{expected=0.10*0.06/0.056;}
    if absf((span as f64)-expected*720.0*1.48/4.0)>2.0{finish(239);}
    if stage==26 && glassShadows{
        if absf((((center>>16)&255) as f64)-118.0)>1.0 || absf((((center>>8)&255) as f64)-189.0)>1.0 || absf(((center&255) as f64)-228.0)>1.0{finish(239);}
    }else if center!=0{finish(239);}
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
fn verifyPaneCamera(stage:i64){
    if rayMode<2 || width!=1280 || height!=720{return;}
    var row:u32[1280];
    memcpy(unsafe_c_bits(unsafe_c_address<c_ptr<u32>>(row[0])) as i64,pixelMap+4*360*1280,5120);
    let rgb=row[..][640] as i64;
    logNum("Camera RGB %ld\0",(rgb>>16)&255);logNum(" %ld\0",(rgb>>8)&255);logNum(" %ld\n\0",rgb&255);
    if stage==21{
        var i:i64=0;var blue:i64=0;while i<1280{
            if (row[..][i]&255)>128{blue+=1;}i+=1;
        }
        logNum("Blue strip pixels %ld\n\0",blue);
        // Solve for the screen slope intersecting the edge after 26 mm
        // of glass with parallel interfaces. All other travel is in air.
        var low=0.0;var high=1.0;i=0;while i<24{
            let slope=0.5*(low+high);
            let inside=slope/sqrt(1.48*1.48*(1.0+slope*slope)-slope*slope);
            if 2.074*slope+0.026*inside<0.88{low=slope;}else{high=slope;}
            i+=1;
        }
        if paneOptics && absf((blue as f64)-720.0*1.48*low)>2.0{finish(239);}
    }
    if !paneOptics{return;}
    let r=(1.48-1.0)/(1.48+1.0);let f=r*r;
    var layers:i64=1;if stage==18 || stage==47 || (stage==46 && paneContact && contactReflections){layers=2;}if stage==19 || stage==51{layers=8;}
    if (stage==48 || stage==49) && traceFromExit(){layers=2;}
    let blueTarget=stage==21 || ((stage==50 || stage==51) && traceFromExit());
    var channel:i64=0;while channel<3{
        var a=1.0;if stage==20{a=0.87;if channel==1{a=0.56;}if channel==2{a=0.23;}}
        let trans=(1.0-f)*(1.0-f)*a/(1.0-f*f*a*a);
        var expected=0.0;
        if channel==0{expected=0.9*(f+trans*f*a);}
        else{
            if channel==1 && !blueTarget{expected=0.6;}
            if channel==2 && blueTarget{expected=0.85;}
            var j:i64=0;while j<layers{expected*=trans;j+=1;}
        }
        let raw=(rgb>>(16-8*channel))&255;
        if absf((raw as f64)-255.0*expected)>1.0{finish(239);}
        channel+=1;
    }
}
fn verifyMirrorContact(stage:i64){
    if rayMode<2 || width!=1280 || height!=720{return;}
    var row:u32[1280];
    memcpy(unsafe_c_bits(unsafe_c_address<c_ptr<u32>>(row[0])) as i64,pixelMap+4*360*1280,5120);
    let rgb=row[..][640] as i64;
    let r=(rgb>>16)&255;let g=(rgb>>8)&255;
    logNum("Mirror sample %ld\0",stage);logNum(" red %ld\0",r);logNum(" green %ld\n\0",g);
    if stage==27 || (stage==28 && !contactReflections){
        if r>1 || g<202 || g>206{finish(234);}
    }else if g>1 || r<228 || r>231{finish(235);}
}
fn verifyDepthStrip(stage:i64){
    if width!=1280 || height!=720 || (rayMode<2 && inspectPass!=24){return;}
    var span:i64=1;if stage==31 || stage==55{span=4;}if stage==32 || stage==56{span=32;}
    var row:u32[64];var leaks:i64=0;var worst:i64=0;var y:i64=0;
    while y<height{
        memcpy(unsafe_c_bits(unsafe_c_address<c_ptr<u32>>(row[0])) as i64,pixelMap+4*(y*width+624),256);
        var x:i64=0;while x<64{
            let rgb=row[..][x] as i64;
            let red=(rgb>>16)&255;let green=(rgb>>8)&255;
            var wrong=red;var expected=green;
            if x>=16 && x<16+span{wrong=green;expected=red;}
            if expected+wrong<254 || (rgb&255)!=0{finish(231);}
            if wrong!=0{leaks+=1;if wrong>worst{worst=wrong;}}
            x+=1;
        }
        y+=1;
    }
    logNum("Strip width %ld\0",span);logNum(" mixed pixels %ld\0",leaks);logNum(" peak channel %ld\n\0",worst);
    if inspectPass==24{
        if stage==33 || !heatFootprint{if leaks==0 || worst<3{finish(232);}}
        else if leaks!=0{finish(232);}
        return;
    }
    if stage>=54 && stage<=60{
        if guideFootprint && (stage<=56 || stage==60){if leaks!=0{finish(232);}}else if leaks==0{finish(232);}
        return;
    }
    if stage==33{if leaks==0 || worst<10{finish(232);}}
    else if depthFootprint && leaks!=0{finish(232);}
}
fn verifyAreaLight(stage:i64){
    if width!=1280 || height!=720 || areaPipe==0{return;}
    var sample:u32[1];
    memcpy(unsafe_c_bits(unsafe_c_address<c_ptr<u32>>(sample[0])) as i64,pixelMap+4*(width*360+640),4);
    let rgb=sample[..][0] as i64;
    logNum("Area stage %ld\0",stage);logNum(" red %ld\0",(rgb>>16)&255);
    logNum(" green %ld\0",(rgb>>8)&255);logNum(" blue %ld\n\0",rgb&255);
    let d2=9.0+2.0/3.0;
    var visible=4.0;
    if stage==37 || (stage==36 && rayMode!=0){visible=0.0;}
    if stage==35 && rayMode!=0{visible=2.0;}
    var i:i64=0;while i<3{
        var power=4.0;if i==1{power=2.0;}if i==2{power=1.0;}
        if stage==38 && rayMode!=0{
            var tint=0.48;if i==1{tint=0.77;}if i==2{tint=0.93;}
            if !glassShadows{tint=0.0;}
            power*=0.96254*tint;
        }
        let expected=255.0*power*visible*(9.0/d2)/(1.0+3.141592654*d2);
        let got=(rgb>>(16-i*8))&255;
        if absf((got as f64)-expected)>2.0{finish(234);}
        i+=1;
    }
}

// Pass 25 isolates direct-light AA before AO, bloom and tone mapping.
// A sloping edge must still mix colors while aligned lines remain sharp.
fn verifyAxialEdge(stage:i64){
    if width!=1280 || height!=720{return;}
    var row:u32[128];var mixed:i64=0;var peak:i64=0;var redPixels:i64=0;var y:i64=296;
    var coverageError=0.0;
    while y<424{
        memcpy(unsafe_c_bits(unsafe_c_address<c_ptr<u32>>(row[0])) as i64,pixelMap+4*(y*width+576),512);
        var x:i64=0;while x<128{
            let rgb=row[..][x] as i64;let r=(rgb>>16)&255;let g=(rgb>>8)&255;
            if r+g<254 || r+g>256 || (rgb&255)!=0{finish(232);}
            if r>g{redPixels+=1;}
            if stage==39{
                // Pixel boundaries cut this 1:4 slope at multiples of a quarter.
                let edge=64.0+0.25*(359.5-(y as f64));
                let covered=sat01((x as f64)+1.0-edge);
                coverageError+=absf((r as f64)-255.0*covered);
            }
            var bleed=r;if g<r{bleed=g;}
            if bleed>0{mixed+=1;}if bleed>peak{peak=bleed;}
            x+=1;
        }
        y+=1;
    }
    logNum("AA stage %ld\0",stage);logNum(" red pixels %ld\0",redPixels);
    logNum(" mixed %ld\0",mixed);logNum(" peak bleed %ld\n\0",peak);
    if stage==39{
        logNum("Red coverage absolute error x100 %ld\n\0",(coverageError*100.0) as i64);
        if axialAA && settings[7]==3 && coverageError>=4500.0{finish(232);}
    }
    if redPixels==0 || redPixels==16384{finish(232);}
    if stage==41 && axialAA && settings[7]==3 && (peak>31 || redPixels!=128){finish(232);}
    if (stage==30 || stage==33 || stage==40) && redPixels!=128{finish(232);}
    if (axialAA && stage!=39 && stage!=41) || settings[7]==0{
        if mixed!=0{finish(232);}
    }else if mixed==0 || peak<3{finish(232);}
}

// A 1/8-pixel camera translation over 16 intervals. Measure changes
// in the signed error so motion in the ideal image is not called flicker.
var previousEdge:f32[16384];
var edgeSpatial:f64=0.0;var edgeTemporal:f64=0.0;var edgeWorst:f64=0.0;
fn testSlope(stage:i64)->f64{
    if stage==43{return -0.25;}if stage==44{return 0.125;}if stage==45{return 0.5;}
    return 0.25;
}
fn coverageIntegral(x:f64)->f64{
    if x<=0.0{return 0.0;}if x>=1.0{return x-0.5;}return 0.5*x*x;
}
fn measureEdgeMotion(stage:i64,frame:i64){
    if width!=1280 || height!=720 || overlap || direct || dma{finish(232);}
    let slope=testSlope(stage);let span=absf(slope);
    var row:u32[128];var y:i64=0;var redPixels:i64=0;
    while y<128{
        memcpy(unsafe_c_bits(unsafe_c_address<c_ptr<u32>>(row[0])) as i64,pixelMap+4*((296+y)*width+576),512);
        let edge=64.0+slope*(63.5-(y as f64))+0.125*(frame as f64);
        var x:i64=0;while x<128{
            let rgb=row[..][x] as i64;let r=(rgb>>16)&255;let g=(rgb>>8)&255;
            if r+g<254 || r+g>256 || (rgb&255)!=0{finish(232);}
            if r>g{redPixels+=1;}
            let d=(x as f64)+1.0-edge;
            let ideal=(coverageIntegral(d+0.5*span)-coverageIntegral(d-0.5*span))/span;
            let residual=(r as f64)-255.0*ideal;
            edgeSpatial+=absf(residual);
            let k=y*128+x;
            if frame>0{
                let change=residual-(previousEdge[..][k] as f64);
                edgeTemporal+=change*change;edgeWorst=maxf(edgeWorst,absf(change));
            }
            previousEdge[k]=residual as f32;x+=1;
        }
        y+=1;
    }
    if (frame==0 && redPixels!=8192) || (frame==16 && redPixels!=7936){finish(232);}
    if frame==16{
        logNum("Motion stage %ld\0",stage);
        logNum(" spatial error per row x1000 %ld\0",(1000.0*edgeSpatial/(17.0*128.0)) as i64);
        logNum(" temporal RMS per pixel x1000 %ld\0",(1000.0*sqrt(edgeTemporal/(16.0*16384.0))) as i64);
        logNum(" peak change x1000 %ld\n\0",(edgeWorst*1000.0) as i64);
        if axialAA && extendCorners && settings[7]==3{
            var bound=31000.0;var rms=3600.0;
            if stage==44{bound=44625.0;rms=3628.0;}if stage==45{bound=33833.0;rms=4132.0;}
            if 1000.0*edgeSpatial/(17.0*128.0)>bound || 1000.0*sqrt(edgeTemporal/(16.0*16384.0))>rms{finish(232);}
        }
    }
}

// Two identical UV patches at z=1.665 span 640 pixels each at 1280x720.
// Translation changes the world coordinates while preserving the texel footprint.
fn vaneTranslationFixture(){
    let old=density;density=18.0;surfaceMode=1.0;material(0.62,0.43,0.28,0.137);
    var i:i64=0;while i<2{
        let x=2.0*(i as f64)-2.0;
        point(x,119.0,1.665,0.0,0.0,1.0);point(x+2.0,119.0,1.665,1.0,0.0,1.0);point(x,121.0,1.665,0.0,1.0,1.0);
        point(x,121.0,1.665,0.0,1.0,1.0);point(x+2.0,119.0,1.665,1.0,0.0,1.0);point(x+2.0,121.0,1.665,1.0,1.0,1.0);
        i+=1;
    }
    standardSurface();density=old;
}
fn verifyVaneTranslation(){
    if width!=1280 || height!=720{return;}
    var row:u32[1280];var error=0.0;var variation=0.0;var y:i64=72;
    while y<648{
        memcpy(unsafe_c_bits(unsafe_c_address<c_ptr<u32>>(row[0])) as i64,pixelMap+4*y*width,5120);
        var x:i64=32;while x<608{
            let a=row[..][x] as i64;let b=row[..][x+640] as i64;let c=row[..][x-1] as i64;
            var shift:i64=0;while shift<24{
                let p=(a>>shift)&255;
                error+=absf((p-((b>>shift)&255)) as f64);
                variation+=absf((p-((c>>shift)&255)) as f64);
                shift+=8;
            }
            x+=1;
        }
        y+=1;
    }
    let samples=576.0*576.0*3.0;
    logNum("Translated normal mean delta x1000000 %ld\n\0",(1000000.0*error/samples) as i64);
    logNum("Adjacent normal mean delta x1000000 %ld\n\0",(1000000.0*variation/samples) as i64);
    if vaneRelief && (variation<0.01*samples || error>0.1*samples){finish(239);}
}
