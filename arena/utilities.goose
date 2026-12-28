var armor:i64=0;
var armorTimer:f64[8];
var armorBlocks:i64=0;
fn installLifts(){
    liftCount=0;
    registerLift(0.0,31.01,6.0);registerLift(0.0,-31.01,6.0);
    registerLift(22.64,2.0,3.6);registerLift(-22.64,-2.0,3.6);
}
fn resetUtilities(){
    armor=0;armorBlocks=0;
    var i:i64=0;while i<8{liftClock[i]=0.0;armorTimer[i]=0.0;i+=1;}
    i=0;while i<liftCount{solids[liftIDs[..][i]].y= -0.125;i+=1;}
}
fn armorX(i:i64)->f64{
    if i<2{return 0.0;}
    var s:f64=1.0;if i%2==0{s= -1.0;}
    if i<4{return s*26.2;}if i<6{return s*8.0;}return s*14.5;
}
fn armorZ(i:i64)->f64{
    if i==0{return -10.0;}if i==1{return 9.0;}
    if i<4{return 0.0;}
    var s:f64=1.0;if i%2==0{s= -1.0;}
    if i<6{return s*34.0;}return s*16.8;
}
fn armorY(i:i64)->f64{if i==2 || i==3{return 3.6;}if i==4 || i==5{return 6.0;}return 0.0;}
fn armorTick(dt:f64){
    var i:i64=0;
    while i<8{
        armorTimer[i]-=dt;
        if armor<100 && armorTimer[..][i]<=0.0 && absf(eyeX-armorX(i))<0.92 && absf(eyeZ-armorZ(i))<0.92 && absf(feet-armorY(i))<1.46{
            armor+=45;if armor>100{armor=100;}armorTimer[i]=18.0;
            pickedKind=3;picked=1.5;soundAt(17,eyeX,eyeY,eyeZ,0.88);
        }
        i+=1;
    }
}
fn machines(t:f64){
    var i:i64=0;
    while i<liftCount{
        let deckBody=solids[..][liftIDs[..][i]];let x=deckBody.x;let z=deckBody.z;let top=deckBody.y+0.125;
        steel();box(x,top-0.125,z,2.64,0.25,2.64);
        bronze();box(x,top-0.177,z,2.68,0.08,2.68);
        var side:f64= -1.0;
        while side<=1.0{
            material(0.2,1.5,2.16,0.0);
            box(x+side*1.21,top+0.012,z,0.061,0.02,2.48);box(x,top+0.012,z+side*1.21,2.36,0.02,0.061);
            if i<2{
                iron();box(x+side*1.39,3.31,z,0.092,6.62,0.11);
                bronze();box(x+side*1.36,top+0.16,z,0.18,0.69,0.27);
            }
            side+=2.0;
        }
        if top>0.3{iron();box(x,(top-0.25)*0.5,z,0.35,top-0.25,0.35);}
        i+=1;
    }
    i=0;
    while i<8{
        if armorTimer[..][i]<=0.0{
            let x=armorX(i);let z=armorZ(i);let y=armorY(i)+0.71+0.09*sin(t*2.7);
            if dockPanels{dockSignal(joint(x,armorY(i),z),1.0,1.0,0.113,5);}else{
                iron();box(x,armorY(i)+0.042,z,1.0,0.084,1.0);
                material(1.34,0.37,2.5,0.0);box(x,armorY(i)+0.101,z,0.76,0.035,0.76);
            }
            originX=x;originZ=z;modelOn=true;rotC=cos(t*1.57);rotS=sin(t*1.57);
            if forgedArmor{
                let pulse=armorPower(i,t);
                if skinReady{modelOn=false;worldRoot(x,y,z,rotC,rotS);queueLitSkin(32,1,0.0,pulse);}
                else{stripScale=pulse;cuirass(joint(x,y,z));stripScale=1.0;}
            }else{
                steel();box(x,y,z,0.61,0.61,0.28);
                var side:f64= -1.0;
                while side<=1.0{
                    bronze();box(x+side*0.326,y+0.24,z,0.22,0.21,0.42);
                    material(1.23,0.35,2.54,0.0);beam(x,y-0.16,z-0.167,x+side*0.24,y+0.131,z-0.167,0.044);
                    side+=2.0;
                }
            }
            modelOn=false;
        }
        i+=1;
    }
}
fn utilityHUD(){
    labelAt(74,746,"ARMOR",2,0xd998ff);number(271,738,armor,3,0xf2daff);
    meter(74,767,219,armor,100,0xc770ff);
}

var forgedArmor:bool=true;
var stripScale:f64=1.0;var armorLuminance:i64=0;
fn armorPower(i:i64,t:f64)->f64{
    if armorLuminance>=80 && armorLuminance<=120{return (armorLuminance as f64)*0.01;}
    return 1.0+0.2*sin(3.21*t+2.399963*(i as f64));
}
fn violetStrip(){material(0.94*stripScale,0.326*stripScale,2.29*stripScale,0.02);}
fn coldSteel(){material(0.56,0.59,0.68,0.49);}
fn cuirass(o:Joint){armorShell(o);armorHardware(o);}
fn armorShell(o:Joint){
    let start=section(-0.253,0.202,0.135,0.044);
    var a=start;var i:i64=0;
    while i<3{
        let t=i as f64;let y= -0.253+0.078*t;
        let w=0.202+0.016*t;let d=0.135+0.011*t;
        bronze();a=finishedBand(o,a,section(y+0.014,w+0.018,d+0.017,0.044),20,0.68);
        coldSteel();a=finishedBand(o,a,section(y+0.064,w+0.027,d+0.022,0.044),20,0.68);
        iron();a=loftBand(o,a,section(y+0.078,w+0.016,d+0.011,0.044),20);
        i+=1;
    }
    bronze();a=finishedBand(o,a,section(0.021,0.286,0.189,0.071),20,0.68);
    coldSteel();a=finishedBand(o,a,section(0.166,0.302,0.217,0.112),20,0.68);
    iron();a=loftBand(o,a,section(0.175,0.294,0.208,0.112),20);
    violetStrip();a=loftBand(o,a,section(0.198,0.294,0.208,0.112),20);
    bronze();a=finishedBand(o,a,section(0.211,0.302,0.215,0.112),20,0.68);
    material(0.38,0.42,0.56,0.48);a=loftBand(o,a,section(0.264,0.269,0.183,0.036),20);
    coldSteel();a=finishedBand(o,a,section(0.283,0.161,0.122,0.024),20,0.68);
    bronze();a=finishedBand(o,a,section(0.327,0.169,0.132,0.024),20,0.68);
    coldSteel();a=finishedBand(o,a,section(0.327,0.146,0.109,0.024),20,0.68);
    iron();a=loftBand(o,a,section(-0.253,0.179,0.112,0.044),20);
    loftBand(o,a,start,20);
    var sign:f64= -1.0;
    while sign<=1.0{
        let p=joint(o.x+sign*0.302,o.y,o.z);
        let rim=section(0.123,0.142,0.18,0.018);
        bronze();var b=finishedBand(p,rim,section(0.144,0.15,0.19,0.018),12,0.73);
        iron();b=loftBand(p,b,section(0.159,0.14,0.18,0.018),12);
        violetStrip();b=loftBand(p,b,section(0.175,0.14,0.18,0.018),12);
        coldSteel();b=finishedBand(p,b,section(0.245,0.133,0.166,0.021),12,0.73);
        bronze();b=finishedBand(p,b,section(0.311,0.095,0.128,0.017),12,0.73);
        coldSteel();b=finishedBand(p,b,section(0.334,0.054,0.085,0.0),12,0.73);
        iron();b=loftBand(p,b,section(0.319,0.038,0.063,0.0),12);
        loftBand(p,b,rim,12);
        bronze();billet(o.x,o.y+0.072,o.z+sign*0.208,0.126,0.135,0.034,0.039);
        violetStrip();billet(o.x,o.y+0.072,o.z+sign*0.228,0.074,0.08,0.011,0.024);
        sign+=2.0;
    }
}

// A recessed hex drive, polished washer and dark pivot under each pauldron.
fn armorPivot(x:f64,y:f64,z:f64,side:f64){
    iron();sleeve(x,y,z,0.053,0.049,side*0.047,12);
    coldSteel();sleeve(x,y,z+side*0.047,0.049,0.041,side*0.006,12);
    bronze();sleeve(x,y,z+side*0.053,0.041,0.029,0.0,12);
    iron();sleeve(x,y,z+side*0.053,0.029,0.029,-side*0.009,12);
    var k:i64=0;while k<6{
        let a=(k as f64)*1.047197551;let b=a+1.047197551;
        let h=z+side*0.044;
        iron();meshTriangle(x,y,h,x+0.034*cos(a),y+0.034*sin(a),h,x+0.034*cos(b),y+0.034*sin(b),h);
        coldSteel();sleeveSegment(x,y,z+side*0.045,side,a,b);
        k+=1;
    }
}
fn sleeveSegment(x:f64,y:f64,z:f64,s:f64,a:f64,b:f64){
    let u=cos(a);let v=sin(a);let w=cos(b);let q=sin(b);let top=z+s*0.012;
    face(x+u*0.023,y+v*0.023,z,0.0,0.0,s*0.012,(w-u)*0.023,(q-v)*0.023,0.0,0.83);
    meshTriangle(x+u*0.023,y+v*0.023,top,x+w*0.023,y+q*0.023,top,x+u*0.011,y+v*0.011,top);
    meshTriangle(x+u*0.011,y+v*0.011,top,x+w*0.023,y+q*0.023,top,x+w*0.011,y+q*0.011,top);
    iron();face(x+u*0.011,y+v*0.011,z,0.0,0.0,s*0.012,(w-u)*0.011,(q-v)*0.011,0.0,0.64);
}
fn armorHardware(o:Joint){
    var side:f64= -1.0;while side<=1.0{
        let p=joint(o.x+side*0.302,o.y,o.z);
        let rim=section(0.054,0.121,0.15,0.017);
        bronze();var b=finishedBand(p,rim,section(0.063,0.129,0.158,0.017),16,0.62);
        coldSteel();b=finishedBand(p,b,section(0.105,0.123,0.156,0.015),16,0.62);
        iron();b=loftBand(p,b,section(0.134,0.112,0.14,0.013),16);
        loftBand(p,b,rim,16);
        var faceSide:f64= -1.0;while faceSide<=1.0{
            armorPivot(p.x,p.y+0.202,p.z+faceSide*0.149,faceSide);
            bronze();billet(p.x-side*0.094,p.y+0.17,p.z+faceSide*0.129,0.048,0.158,0.044,0.013);
            faceSide+=2.0;
        }
        side+=2.0;
    }
}

// The chassis stays in the static scene. The twelve light segments follow
// the pickup's availability and use linear radiance for camera and ray hits.
var dockPanels:bool=true;
fn dockShape(width:f64,depth:f64)->DeckProfile{
    return DeckProfile{w:width*0.5,d:depth*0.5,cut:0.146};
}
fn dockBody(o:Joint,width:f64,depth:f64,h:f64){
    let p=dockShape(width,depth);
    iron();deckBevel(o,p,0.018,-0.014,0.0,h*0.27);
    bronze();deckBevel(o,p,0.0,h*0.27,0.0,h*0.40);
    steel();deckBevel(o,p,0.0,h*0.40,0.0,h-0.034);
    coldSteel();deckBevel(o,p,0.0,h-0.034,0.032,h);
    steel();deckBevel(o,p,0.032,h,0.064,h);
    iron();deckBevel(o,p,0.064,h,0.071,h-0.009);
    deckBevel(o,p,0.071,h-0.009,0.115,h-0.009);
    bronze();deckBevel(o,p,0.115,h-0.009,0.124,h);
    material(0.32,0.36,0.43,0.42);deckBevel(o,p,0.124,h,0.146,h);
    iron();deckBevel(o,p,0.146,h,0.157,h-0.016);deckLid(o,p,0.157,h-0.016);
    var i:i64= -3;while i<=3{
        let length=width-0.442-0.018*absf(i as f64);
        material(0.392,0.421,0.458,0.41);
        box(o.x,o.y+h-0.012,o.z+0.057*(i as f64),length,0.016,0.032);
        i+=1;
    }
    var side:f64= -1.0;while side<=1.0{
        var end:f64= -1.0;while end<=1.0{
            let x=o.x+side*(p.w-0.174);let z=o.z+end*(p.d-0.048);
            iron();revolve(x,o.y+h-0.002,z,0.016,0.012,0.008,6);
            hexSocket(x,o.y+h+0.006,z,0.012/0.0058);
            end+=2.0;
        }
        side+=2.0;
    }
}
fn installDocks(){
    standardSurface();var i:i64=0;while i<12{
        if i<8{
            dockBody(joint(rackX(i),rackY(i),rackZ(i)),1.52,0.92,0.249);
            dockBody(joint(armorX(i),armorY(i),armorZ(i)),1.0,1.0,0.113);
        }
        dockBody(joint(supplyX(i),supplyY(i),supplyZ(i)),0.89,0.89,0.101);i+=1;
    }
}
fn dockSignal(o:Joint,w:f64,d:f64,h:f64,id:i64){
    if id==1{luminous(2.58,0.84,0.041);}
    else if id==2{luminous(0.067,1.84,1.57);}
    else if id==3{luminous(2.73,0.105,0.026);}
    else if id==4{luminous(1.48,0.14,2.77);}
    else if id==5{luminous(1.18,0.19,2.73);}
    else if id==6{luminous(0.042,2.24,1.11);}
    else{luminous(2.57,1.38,0.091);}
    deckLights(o,dockShape(w,d),0.075,0.111,h-0.006);
    standardSurface();
}
