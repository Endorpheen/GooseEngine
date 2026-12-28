fn testStory(){
    testWarp();
    bench=1;bossOnly=false;beginFilm(1);filmPreview=true;
    filmTime=3.0;filmCamera();if eyeY<24.0 || nightmare!=0.0{finish(123);}
    filmTime=14.0;filmCamera();if nightmare<0.5{finish(124);}
    filmTime=23.0;filmCamera();if eyeY>12.0{finish(125);}
    health=19;armor=71;items=3;questStages[0]=3;
    filmTime=40.45;filmCamera();
    if !arrivalReady || active || page!=8 || film!=1 || exploring() || bossLive || waveNo!=0{finish(126);}
    if health!=100 || armor!=0 || items!=0 || questStages[..][0]!=0 || matchTime!=0.0{finish(126);}
    filmTime=41.98;filmCamera();if !arrivalReady || active || matchTime!=0.0 || spawned!=0{finish(126);}
    filmTime=42.01;filmCamera();if page!=0 || !active || film!=0 || bossLive{finish(126);}
    beginFilm(2);filmTime=9.0;filmCamera();if eyeY<24.0{finish(127);}
    keyAction(9);if page!=7 || film!=0{finish(128);}
    beginFilm(3);filmTime=12.0;filmCamera();if eyeY>2.0{finish(129);}
    keyAction(65);if page!=6 || film!=0{finish(130);}
    beginFilm(1);filmTime=41.0;filmCamera();keyAction(9);
    if arrivalReady || !exploring() || page!=0 || film!=0 || matchTime!=0.0{finish(131);}
    puts(cs("PASS staging resets the run before visibility, holds input and supports late skip\0"));
    beginFilm(1);keyAction(36);if page!=0 || film!=0 || !active{finish(131);}
    filmPreview=false;
    if !exploring() || eyeX<46.0 || insideFinal(eyeX,eyeZ){finish(195);}
    puts(cs("PASS timed prologue, both outcomes and three skip keys\0"));
}
fn testJourney(){
    bench=1;bossOnly=false;startGame(false);trigger=false;pressed=false;
    if !exploring() || eyeX<46.0{finish(196);}
    var i:i64=0;while i<6000{
        if i==2000{eyeX=64.0;eyeZ=32.0;}
        if i==4000{eyeZ= -32.0;}
        encounterTick(0.008);i+=1;
    }
    if !exploring() || spawned!=0 || killed!=0 || attackCount!=0 || survivors()!=0{finish(197);}
    gamePath=cs("build/journey.sav\0");bench=0;saveGame();active=false;
    let f=fopen(gamePath,cs("rb\0"));if f==0{finish(198);}
    if fread(unsafe_c_bits(unsafe_c_address<c_ptr<f64>>(checkpoint[0])) as i64,8,147,f)!=147{finish(199);}fclose(f);
    bench=1;startGame(true);
    if !exploring() || eyeZ!= -32.0 || spawned!=0{finish(200);}
    puts(cs("PASS peaceful bath, garden and circus with exploration checkpoint\0"));
    startGame(false);i=0;
    while i<580 && spawned==0{
        walkToFinal();var remaining=1.0/60.0;
        while remaining>0.0{let dt=minf(remaining,0.008);matchTime+=dt;combat(dt);remaining-=dt;}
        if !insideFinal(eyeX,eyeZ) && (!exploring() || spawned!=0){finish(201);}i+=1;
    }
    keys[settings[16]]=false;keys[settings[18]]=false;
    if waveNo!=1 || spawned!=1 || bossLive || killed!=0{finish(202);}
    let wait=waveDelay;enterFinal();if wait!=waveDelay{finish(203);}
    storeFlock();clearFlock();restoreFlock();
    if waveNo!=1 || spawned!=1 || survivors()!=1{finish(204);}
    puts(cs("PASS crossing the marked final gate starts exactly one encounter and restores wave state\0"));
}
fn testWarp(){
    testAreaLight();
    testDrape();
    testHangingSheet();
    testClothStream();
    let oldCount=countV;let oldBuffer=buffered;
    sceneTime=14.3;sceneBend=0.72;
    let x= -1.42;let y=31.495;let z=1.115;
    let p=scenePosition(x,y,z);
    if absf(p.x-x-0.72*(0.62*sin(y*1.9+z+14.3*1.5)+0.088*z))>0.000001{finish(234);}
    if absf(p.y-y-0.72*0.52*sin(x*1.2+z*0.7+14.3*1.9))>0.000001{finish(235);}
    let n=sceneNormal(x,y,z,1.0,0.0,0.0);
    let u=unitJoint(vectorTo(scenePosition(x,y-0.001,z),scenePosition(x,y+0.001,z)));
    let v=unitJoint(vectorTo(scenePosition(x,y,z-0.001),scenePosition(x,y,z+0.001)));
    if !(absf(jdot(u,n))<0.00001 && absf(jdot(v,n))<0.00001 && absf(jlength(n)-1.0)<0.00001){finish(236);}
    countV=0;buffered=0;
    panelBlock(1.0,30.0,0.0,2.0,0.5,1.0,0.75);
    if buffered!=132{finish(237);}
    let edge=coatPos(0);let side=coatPos(36);let floorEdge=coatPos(60);
    if jlength(vectorTo(edge,side))>0.000001 || jlength(vectorTo(edge,floorEdge))>0.000001{finish(238);}
    sceneBend=0.0;sceneTime=0.0;countV=oldCount;buffered=oldBuffer;
    puts(cs("PASS deformed panel corners, emitter coordinates and surface normal tangency\0"));
}

// A shared separating plane for all four vertices also separates the
// interiors of both triangles, including diagonal edges near the corner.
fn testDrape(){
    var p:Joint[192];var tick:i64=0;var least:f64=1.0;var cells:i64=0;
    while tick<=36{
        let t=(tick as f64)*0.5;
        let amplitude=easeTime(5.1,16.3,t);
        var j:i64=0;while j<=59{
            var i:i64=0;while i<=60{
                let b=(j%3)*64+i;
                let here=coverSample(i,j,t,amplitude);p[b]=here;
                if !(here.y>30.04){finish(242);}
                if j>0 && i>0{
                    let a=((j+2)%3)*64+i;
                    let top=minf(minf(p[a-1].y,p[a].y),minf(p[b-1].y,here.y))-30.849;
                    let left=1.84-maxf(maxf(p[a-1].x,p[a].x),maxf(p[b-1].x,here.x));
                    let right=minf(minf(p[a-1].x,p[a].x),minf(p[b-1].x,here.x))-3.90;
                    let foot= -2.125-maxf(maxf(p[a-1].z,p[a].z),maxf(p[b-1].z,here.z));
                    let gap=maxf(maxf(top,foot),maxf(left,right));
                    least=minf(least,gap);cells+=1;
                    if j>1{
                        let normal=patchNormal(p[..],j-1,i-1,60,59);
                        if !(absf(jlength(normal)-1.0)<0.00001){finish(243);}
                    }
                }
                i+=1;
            }
            j+=1;
        }
        tick+=1;
    }
    logNum("Drape cells %ld\0",cells);logNum(" minimum separation um %ld\n\0",(least*1000000.0) as i64);
    if cells!=130980 || !(least>0.0){finish(244);}
    let center=joint(2.382,30.989,0.966);let size=joint(0.477,0.14,0.35);
    var i:i64=0;while i<=24{
        var j:i64=0;while j<=18{
            let u=(i as f64)/12.0-1.0;let v=(j as f64)/9.0-1.0;
            let a=cushionPoint(center,size,u,v,1.0,0.38);
            let b=cushionPoint(center,size,u,v,-1.0,0.38);
            if i==0 || i==24 || j==0 || j==18{
                if jlength(vectorTo(a,b))>0.000001{finish(245);}
            }else if !(a.y>b.y){finish(245);}
            j+=1;
        }
        i+=1;
    }
    puts(cs("PASS drape clearance before scene warp, unit normals and closed cushion seam\0"));
}
fn testAreaLight(){
    let center=joint(1.0,2.0,3.0);let u=joint(2.0,0.0,0.0);let v=joint(0.0,-1.5,0.0);
    setAreaLight(center,u,v,joint(3.0,2.0,1.0));
    if !areaActive || lightWords*4>16384 || areaBase+24!=lightWords{finish(242);}
    var i:i64=0;var mass=0.0;var x=0.0;var y=0.0;var moment=0.0;
    while i<4{
        let k=areaBase+i*4;let w=lightRecords[..][k+3] as f64;
        let dx=(lightRecords[..][k] as f64)-center.x;
        mass+=w;x+=w*dx;y+=w*((lightRecords[..][k+1] as f64)-center.y);moment+=w*dx*dx;
        i+=1;
    }
    if absf(mass-12.0)>0.00001 || absf(x)+absf(y)>0.00001 || absf(moment-16.0)>0.00001 || lightRecords[..][areaBase+18]!= -1.0{finish(243);}
    setAreaLight(center,u,u,center);if areaActive{finish(244);}
    let d=roomDirection();
    if absf(jlength(d)-1.0)+absf(d.x+roomSlopeX*d.y)+absf(d.z-roomSlopeZ*d.y)>0.000001{finish(245);}
    puts(cs("PASS area light quadrature moments, facing, degeneracy and shadow projection alignment\0"));
}

fn testHangingSheet(){
    var flatRow:Joint[3];flatRow[0]=joint(-1.0,0.0,0.0);flatRow[1]=joint(0.0,0.0,0.0);flatRow[2]=joint(1.0,0.0,0.0);
    if foldAccess(flatRow[..],0,1,2,joint(0.0,0.0,-1.0))!=1.0{finish(242);}
    flatRow[1]=joint(0.0,0.0,1.0);
    if absf(foldAccess(flatRow[..],0,1,2,joint(0.0,0.0,1.0))-sqrt(0.5))>0.000001{finish(242);}
    var p:Joint[192];var tick:i64=0;var segments:i64=0;
    while tick<=36{
        let t=0.5*(tick as f64);let wind=0.29+0.68*easeTime(5.1,16.3,t);
        var side:f64= -1.0;while side<=1.0{
            let sheet=windowPanel(side);let step=sheet.drop/24.0;
            var j:i64=0;while j<=24{
                let base=(j%3)*64;let prev=((j+2)%3)*64;
                var i:i64=0;while i<=60{
                    let u=(i as f64)/60.0;var previous=sheet.rail;
                    if j>0{previous=p[..][prev+i];}
                    let q=hangingPoint(sheet,u,(j as f64)/24.0,t,wind,previous,step);
                    if j==0 && i%10==0{
                        let pin=joint(sheet.rail.x+u*sheet.width,sheet.rail.y,sheet.rail.z);
                        if jlength(vectorTo(q,pin))>0.000001{finish(242);}
                    }
                    if j>0{
                        if !(absf(jlength(vectorTo(previous,q))-step)<0.000001 && q.y<previous.y){finish(242);}
                        segments+=1;
                    }
                    if !(q.z<3.214 && q.y>30.04){finish(242);}
                    p[base+i]=q;
                    if j>1{
                        let normal=patchNormal(p[..],j-1,i,60,24);
                        if !(absf(jlength(normal)-1.0)<0.00001){finish(242);}
                    }
                    i+=1;
                }
                j+=1;
            }
            side+=2.0;
        }
        tick+=1;
    }
    logNum("Hanging segments checked %ld\n\0",segments);
    puts(cs("PASS suspended fabric pins, vertical rest lengths, smooth normals and sill clearance before warp\0"));
}

fn testClothStream(){
    var vertices:f32[96];var cache:f32[32];
    var i:i64=0;while i<96{vertices[i]= -7.0;i+=1;}
    i=0;while i<32{cache[i]=i as f32;i+=1;}
    let prior=countV;let oldBuffer=buffered;
    clothCell(vertices[..],false,1,cache[..],1,3,joint(1.0,0.5,0.25));
    if countV!=prior || buffered!=oldBuffer{finish(242);}
    i=0;while i<12{
        if vertices[..][i]!= -7.0 || vertices[..][84+i]!= -7.0{finish(242);}i+=1;
    }
    i=0;while i<6{
        var sample=i;if i==3{sample=2;}if i==4{sample=1;}if i==5{sample=3;}
        let k=(i+1)*12;
        if vertices[..][k]!=(8*sample) as f32 || vertices[..][k+11]!=(8*sample+7) as f32{finish(242);}
        if absf((vertices[..][k+6] as f64)-0.215)>0.000001{finish(242);}
        i+=1;
    }
    if fabricSize(0)!=21240 || fabricSize(1)!=8640 || fabricSize(2)!=8640{finish(242);}
    puts(cs("PASS independent fabric output, triangle order, color, sentinels and job capacities\0"));
}
