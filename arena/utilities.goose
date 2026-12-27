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
            iron();box(x,armorY(i)+0.042,z,1.0,0.084,1.0);
            material(1.34,0.37,2.5,0.0);box(x,armorY(i)+0.101,z,0.76,0.035,0.76);
            originX=x;originZ=z;modelOn=true;rotC=cos(t*1.57);rotS=sin(t*1.57);
            steel();box(x,y,z,0.61,0.61,0.28);
            var side:f64= -1.0;
            while side<=1.0{
                bronze();box(x+side*0.326,y+0.24,z,0.22,0.21,0.42);
                material(1.23,0.35,2.54,0.0);beam(x,y-0.16,z-0.167,x+side*0.24,y+0.131,z-0.167,0.044);
                side+=2.0;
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
