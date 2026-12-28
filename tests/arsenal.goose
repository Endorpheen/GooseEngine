fn testArsenal(){
    checkTurnedParts();
    checkRackJoints();
    bossOnly=true;bench=1;startGame(false);
    selectWeapon(4);if equipped!=0{finish(111);}
    var i:i64=0;
    while i<4{
        eyeX=rackX(i);eyeZ=rackZ(i);feet=rackY(i);eyeY=feet+1.72;
        rackTick(0.008);
        if equipped!=i+1 || !unlocked[..][i+1] || ammo!=capacity(i+1){finish(112);}
        i+=1;
    }
    puts(cs("PASS locked slots and four world weapon pickups\0"));
    wheel(1);if equipped!=0{finish(113);}
    var last:i64=0;i=0;
    while i<5{
        selectWeapon(i);let before=ammo;let previous=nextActor;
        shoot();
        if ammo!=before-1 || shotType[..][previous]!=i || absf(cooldown-intervalFor(i))>0.0001{finish(114);}
        let count=nextActor-previous;
        if (i==1 && count!=7) || (i!=1 && count!=1){finish(115);}
        last=previous;i+=1;
    }
    wheel(1);if equipped!=0 || ammo!=35 || shotType[..][last]!=4{finish(116);}
    wheel(-1);if equipped!=4 || ammo!=1 || reserve!=1{finish(117);}
    puts(cs("PASS magazine isolation, fire modes, switching and launch identity\0"));
    gamePath=cs("build/fourth-arsenal.sav\0");armor=38;
    bench=0;saveGame();bench=1;active=false;
    resetArsenal();let file=fopen(gamePath,cs("rb\0"));
    if file==0{finish(118);}
    if fread(unsafe_c_bits(unsafe_c_address<c_ptr<f64>>(checkpoint[0])) as i64,8,147,file)!=147{finish(119);}
    fclose(file);startGame(true);
    if equipped!=4 || armor!=38 || ammo!=1 || reserve!=1 || !unlocked[..][3]{finish(120);}
    puts(cs("PASS restored inventory, armor and ammunition\0"));
    bossOnly=false;startGame(false);
    flock[0]=Hunter{x:0.0,y:1.6,z:0.0,c:1.0,s:0.0,hp:3,wait:0.0,dive:0.0,cry:0.0,flash:0.0,tx:0.0,tz:0.0};flock[1]=Hunter{x:1.5,y:1.6,z:0.0,c:1.0,s:0.0,hp:3,wait:0.0,dive:0.0,cry:0.0,flash:0.0,tx:0.0,tz:0.0};
    let prior=total;solid(0.76,1.5,0.0,0.1,3.0,2.4);
    splash(0.0,1.6,-0.36,-1,3);
    if flock[..][0].hp>0 || flock[..][1].hp!=3{finish(121);}
    total=prior;splash(0.0,1.6,-0.36,-1,4);
    if killed!=2{finish(122);}
    puts(cs("PASS splash damage, cover and no duplicate kills\0"));
}
fn checkTurnedParts(){
    let oldCount=countV;let oldBuffer=buffered;let prior=localMesh;
    let rx=rollC;let ry=rollS;let angle=viewRoll;
    let cp=cpitch;let sp=spitch;let cy=cyaw;let sy=syaw;
    localMesh=true;buffered=0;countV=0;
    cyaw=1.0;syaw=0.0;cpitch=1.0;spitch=0.0;
    viewRoll=0.48;rollC=cos(viewRoll);rollS=sin(viewRoll);
    sleeve(0.0,0.0,0.3,0.1,0.07,0.2,12);
    if buffered!=192{finish(117);}
    var i:i64=0;while i<192{
        let k=i*12;
        let a=(-(data[..][k+11] as f64)-2.12)/0.032;
        let x=cos(a);let y=sin(a);
        let n=joint(x,y,(data[..][k+7] as f64)+0.16*x-0.074*y);
        let tangent=vectorTo(coatPos(i),coatPos(i+1));
        if absf(jdot(n,tangent))>0.00002{finish(117);}
        let along=(data[..][k+20]-data[..][k+8]) as f64;
        let around=(data[..][k+33]-data[..][k+9]) as f64;
        if absf(along-0.2)>0.00001 || absf(around-0.17*3.141592654/32.0)>0.00001{finish(117);}
        if i<186 && absf((data[..][k+35]-data[..][k+83]) as f64)>0.00001{finish(117);}
        i+=6;
    }
    buffered=0;sleeve(0.0,0.0,0.3,0.0,0.1,0.01,12);
    if buffered!=96{finish(117);}
    i=0;while i<buffered{
        let p=coatPos(i);
        if jlength(jcross(vectorTo(p,coatPos(i+1)),vectorTo(p,coatPos(i+2))))<0.0001{finish(117);}
        i+=3;
    }
    localMesh=prior;countV=oldCount;buffered=oldBuffer;
    rollC=rx;rollS=ry;viewRoll=angle;cpitch=cp;spitch=sp;cyaw=cy;syaw=sy;
    puts(cs("PASS rolled barrel normals, arc coordinates, sector continuity and full-area end caps\0"));
}

fn checkRackJoints(){
    var i:i64=0;while i<256{
        let t=0.07*(i as f64);let station=i%8;let id=1+station%4;
        let p=joint(rackX(station),rackY(station)+0.93+0.12*sin(2.4*t),rackZ(station));
        let angle=t*0.91+(station as f64);let c=cos(angle);let s=sin(angle);
        let count=rackJoints(id,p,angle,t);
        var j:i64=0;while j<count{
            var rest=joint(0.13,0.1,0.53);var target=rest;
            if id==2 && j>0{
                let a=((j-1) as f64)*1.04719755;let b=a+t*1.26;
                rest=joint(0.113*cos(a)+0.044,0.113*sin(a),0.514);
                target=joint(0.113*cos(b)+0.044,0.113*sin(b),0.514);
            }
            if id==4 && j==1{
                rest=joint(0.0,0.055,0.858);
                target=joint(0.0,0.055,0.858+0.012*sin(t*9.0));
            }
            let expected=joint(p.x+1.48*(target.x*c-(target.z-0.67)*s),p.y+target.y*1.48,p.z+1.48*(target.x*s+(target.z-0.67)*c));
            if jlength(vectorTo(expected,transformed(transforms[..][j],rest)))>0.000001{finish(117);}
            j+=1;
        }
        if (id==2 && count!=7) || (id==4 && count!=2) || ((id==1 || id==3) && count!=1){finish(117);}
        i+=1;
    }
    puts(cs("PASS 256 rack poses, six independent barrel orbits and centered core expansion\0"));
}
