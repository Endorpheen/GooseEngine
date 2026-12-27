fn installPortals(){
    doorCount=0;let east=1.570796327;
    addDoor(46.0,0.0,-10.0,east,6.0,5.0,0,754.0);
    addDoor(64.0,0.0,-20.0,0.0,6.0,6.0,1,389.0);
    addDoor(82.0,0.0,-10.0,east,6.0,5.0,2,1270.0);
    addDoor(30.0,0.0,-10.0,east,4.0,3.2,3,642.0);
    addDoor(64.0,0.0,20.0,0.0,6.0,6.0,4,284.0);
    addDoor(88.0,0.0,-20.0,0.0,5.0,5.0,5,217.0);
    addDoor(85.0,0.0,-33.0,east,4.0,5.9,1,428.0);
    addDoor(46.0,0.0,10.0,east,6.0,5.0,0,812.0);
    addDoor(82.0,0.0,10.0,east,6.0,5.0,2,1180.0);
    addDoor(30.0,0.0,10.0,east,4.0,3.2,3,659.0);
    addDoor(0.0,0.0,-13.0,0.0,8.0,6.4,5,287.0);
    var s:f64= -1.0;while s<=1.0{
        var v:f64= -1.0;while v<=1.0{
            addDoor(s*12.0,0.0,v*8.25,east,4.5,6.0,3,890.0);
            var j:i64=0;while j<2{
                let x=s*(8.0+13.0*(j as f64));
                addDoor(x,0.0,v*23.0,0.0,5.0,3.17,3,686.0);
                addDoor(x,3.6,v*23.0,0.0,5.0,4.4,3,512.0);j+=1;
            }
            v+=2.0;
        }
        s+=2.0;
    }
    addDoor(64.0,0.0,60.0,0.0,6.4,6.72,1,584.0);
    portalLinks();
}
fn gilded(){material(1.301,0.889,0.346,0.453);}
fn basalt(){material(0.272,0.221,0.219,0.158);}
fn gateLine(x:f64,y:f64,z:f64,a:f64,b:f64,w:f64){
    let u=a-x;let v=b-y;let k=0.5*w/sqrt(maxf(0.00001,u*u+v*v));
    face(x+v*k,y-u*k,z,u,v,0.0,-v*k*2.0,u*k*2.0,0.0,1.0);
}
fn medallion(x:f64,y:f64,z:f64,r:f64,teeth:i64){
    var i:i64=0;while i<teeth{
        let a=6.283185307*(i as f64)/(teeth as f64);let b=a+3.141592654/(teeth as f64);
        meshTriangle(x+r*cos(a),y+r*sin(a),z,x+r*0.22*cos(b),y+r*0.22*sin(b),z+0.036,x+r*0.67*cos(b),y+r*0.67*sin(b),z);
        i+=1;
    }
    sleeve(x,y,z,0.0,r*0.21,0.058,10);
}
fn blueGate(s:f64,d:f64){
    var i:i64=0;while i<12{
        let y=0.244+0.5*(i as f64);
        var j:i64=0;while j<4{
            let x=(0.375+(j as f64)*0.75)*s;let tint=noise(x,y);
            material(0.064,0.302+tint*0.092,0.782+tint*0.16,0.319);
            billet(x,y,0.146*d,0.732,0.476,0.066,0.028);j+=1;
        }
        i+=1;
    }
    gilded();var j:i64=0;while j<6{
        let x=(0.25+(j as f64)*0.5)*s;
        medallion(x,0.475,d*0.223,0.194,9);medallion(x,5.49,d*0.223,0.194,9);j+=1;
    }
    // A winged lion in raised metal, mirrored on the two glazed leaves.
    oval(s*1.52,2.95,d*0.203,0.856,0.337,0.156,0.074*s,0.117,12);
    oval(s*0.773,3.252,d*0.198,0.338,0.489,0.168,-0.21*s,0.19,11);
    oval(s*0.507,3.573,d*0.202,0.318,0.248,0.188,0.0,0.12,11);
    var k:i64=0;while k<10{
        let u=(k as f64)/10.0;
        tube(1.12*s,3.12,d*0.21,(1.41+1.23*u)*s,4.79-1.024*u,d*0.264,0.082,6);k+=1;
    }
    k=0;while k<4{
        let x=s*(0.774+0.42*(k as f64));let a=x+s*((k as f64)-1.2)*0.138;
        tube(x,2.88,d*0.21,a,2.057,d*0.227,0.093,7);tube(a,2.057,d*0.227,a-0.21*s,2.02,d*0.227,0.089,7);k+=1;
    }
    gilded();var mane:i64=0;while mane<7{
        let a=0.264*(mane as f64);
        tube(s*(0.62+0.142*sin(a)),3.694-0.058*(mane as f64),0.351*d,s*(0.966+0.143*cos(a)),3.51-0.072*(mane as f64),0.287*d,0.036,6);mane+=1;
    }
    iron();oval(s*0.456,3.626,d*0.393,0.053,0.041,0.024,0.0,0.0,6);
    gilded();gateLine(0.132*s,1.79,0.201*d,2.87*s,1.79,0.073);
}
fn gothicGate(s:f64,d:f64){
    timber();var k:i64=0;while k<7{
        let x=s*(0.224+0.425*(k as f64));
        billet(x,3.0,d*0.142,0.413,5.901,0.116,0.055);
        gateLine(x,0.61,d*0.207,x,5.24,0.048);k+=1;
    }
    standardSurface();
    var i:i64=0;while i<3{
        let y=0.84+2.01*(i as f64);iron();billet(1.626*s,y,0.237*d,2.73,0.17,0.072,0.078);
        var j:i64=0;while j<6{
            let x=s*(0.49+0.43*(j as f64));bronze();sleeve(x,y,d*0.277,0.058,0.0,d*0.052,7);j+=1;
        }
        var side:f64= -1.0;while side<=1.0{
            iron();tube(1.36*s,y,d*0.242,0.68*s,y+side*0.45,d*0.245,0.051,6);
            tube(0.68*s,y+side*0.45,d*0.245,0.37*s,y+side*0.34,d*0.245,0.042,6);
            side+=2.0;
        }
        i+=1;
    }
    bronze();forgedLoop(s*0.426,2.577,0.349*d,0.0,0.198,0.222,0.047,19,6);
    material(0.428,0.363,0.301,0.15);
    var f:i64= -3;while f<=3{
        let x=2.549*s+(f as f64)*0.084;let bend=0.033*(f as f64);
        tube(x,2.52,0.279*d,x-bend,3.396,0.367*d,0.052,7);f+=1;
    }
    oval(s*2.549,3.749,0.42*d,0.061,0.124,0.089,0.0,-0.28,7);
    basalt();oval(s*2.549,3.82,0.24*d,0.26,0.41,0.18,0.0,-0.32,12);
    oval(s*2.549,3.167,0.201*d,0.379,0.59,0.19,0.0,-0.334,12);
    var u:f64= -1.0;while u<=1.0{
        iron();oval(s*2.549+u*0.11,3.9,0.4*d,0.06,0.047,0.041,u*0.019,0.0,7);u+=2.0;
    }
}
fn graniteGate(s:f64,d:f64){
    material(0.448,0.286,0.228,0.142);billet(1.5*s,3.0,0.152*d,2.914,5.883,0.096,0.149);
    gilded();var j:i64=0;while j<4{
        let x=(0.44+(j as f64)*0.69)*s;
        gateLine(x-0.32*s,0.31,0.234*d,x-0.32*s,5.67,0.027);
        var i:i64=0;while i<7{
            let y=0.607+0.721*(i as f64);let z=0.235*d;
            if (i+j)%3==0{
                gateLine(x,y-0.274,z,x,y+0.085,0.048);gateLine(x-0.166,y,z,x+0.166,y,0.051);
                forgedLoop(x,y+0.172,z,0.0,0.072,0.106,0.019,8,4);
            }else if (i+j)%3==1{
                gateLine(x-0.213,y,z,x,y+0.114,0.044);gateLine(x,y+0.114,z,x+0.213,y,0.044);
                gateLine(x-0.213,y,z,x,y-0.114,0.044);gateLine(x,y-0.114,z,x+0.213,y,0.044);
                oval(x,y,z,0.065,0.081,0.039,0.0,0.0,6);
            }else{
                gateLine(x-0.167,y-0.15,z,x+0.196,y-0.15,0.041);
                gateLine(x+0.166,y-0.129,z,x-0.135,y+0.242,0.059);
            }
            i+=1;
        }
        j+=1;
    }
}
fn airlock(s:f64,d:f64){
    let leaf=1+ifSide(s);bindRigid(leaf);
    material(0.294,0.329,0.363,0.47);billet(1.51*s,3.0,0.13*d,2.897,5.859,0.114,0.341);
    var i:i64=0;while i<3{
        let y=1.22+1.76*(i as f64);
        iron();billet(1.51*s,y,0.211*d,2.128,1.417,0.074,0.258);
        steel();billet(1.51*s,y,0.256*d,1.906,1.213,0.049,0.171);
        if i==1{ember();box(1.51*s,y,0.293*d,1.492,0.067,0.035);}
        i+=1;
    }
    i=0;while i<9{
        let y=0.96+0.46*(i as f64);
        material(1.21,0.76,0.144,0.262);gateLine(0.112*s,y,0.226*d,0.341*s,y+0.213,0.107);i+=1;
    }
    bronze();tube(s*2.771,0.75,0.229*d,s*2.771,5.279,0.229*d,0.096,9);
    iron();tube(s*2.771,2.0,0.229*d,s*2.771,4.51,0.229*d,0.137,10);
    bindRigid(6+ifSide(s));
    bronze();billet(1.46*s,3.0,0.334*d,0.841,0.781,0.133,0.173);
    iron();sleeve(1.46*s,3.0,0.407*d,0.302,0.327,0.074*d,12);
    steel();sleeve(1.46*s,3.0,0.481*d,0.326,0.0,0.021*d,12);
    material(1.82,0.42,0.071,0.0);box(s*1.46,3.0,0.519*d,0.089,0.483,0.03);
    var tooth:i64=0;while tooth<10{
        let a=0.62831853*(tooth as f64);bronze();
        sleeve(s*1.46+0.357*cos(a),3.0+0.357*sin(a),0.424*d,0.048,0.037,d*0.073,6);tooth+=1;
    }
    bindRigid(leaf);
}
fn livingDoor(s:f64,d:f64){
    material(0.413,0.188,0.241,-0.61);var i:i64=0;
    while i<11{
        bindRigid(4+ifSide(s)*11+i);
        let h=0.29+0.531*(i as f64);let reach=0.261+absf(h-3.0)*0.344;
        let x=s*reach;let y=3.0+(h-3.0)*0.813;
        tube(2.94*s,h,0.214*d,1.79*s,h+0.159,0.317*d,0.122,9);
        tube(1.79*s,h+0.159,0.317*d,x,y,0.237*d,0.089,9);
        i+=1;
    }
    bindRigid(1+ifSide(s));
    material(0.062,0.21,0.18,0.31);oval(s*1.398,3.006,0.221*d,0.754,0.938,0.268,0.11*s,-0.12,17);
    material(0.21,1.973,1.032,0.063);oval(s*1.398,3.006,0.467*d,0.394,0.44,0.113,0.0,0.0,12);
    iron();oval(s*1.398,3.006,0.568*d,0.093,0.397,0.045,s*0.047,0.0,10);
}
fn prismDoor(s:f64,d:f64){
    surfaceMode= -3.07;material(0.419,0.489,0.82,0.029);
    face(s*0.05,0.03,d*0.047,s*2.89,0.0,0.0,0.0,5.91,0.0,1.0);standardSurface();
    var i:i64=0;while i<8{
        let p=(i as f64)*0.098;
        material(0.6+p,0.17,1.93-p,0.11);
        gateLine(s*(0.141+p),3.0,0.087*d,1.487*s,5.883-p,0.044);
        gateLine(s*(0.141+p),3.0,0.087*d,1.487*s,0.117+p,0.044);
        gateLine(s*(2.86-p),3.0,0.087*d,1.487*s,5.883-p,0.044);
        gateLine(s*(2.86-p),3.0,0.087*d,1.487*s,0.117+p,0.044);i+=1;
    }
}
fn portalMesh(style:i64){
    portalStyle=style;bindRigid(0);var s:f64= -1.0;
    while s<=1.0{
        bindRigid(0);
        if style==0{ziggurat(s);}else if style==1{ogive(s);}else if style==3{pressureFrame(s);}else if style==4{carapace(s);}
        else{basalt();billet(3.34*s,3.0,0.0,0.679,6.71,0.99,0.117);}
        var d:f64= -1.0;
        var leaf:i64=1;if s>0.0{leaf=2;}bindRigid(leaf);
        if style!=5{iron();box(1.5*s,3.0,0.0,2.994,5.979,0.231);}
        if style<=1{bronze();tube(2.91*s,0.12,0.0,2.91*s,5.96,0.0,0.131,9);}
        d= -1.0;while d<=1.0{
            if style==0{blueGate(s,d);}else if style==1{gothicGate(s,d);}
            else if style==2{graniteGate(s,d);}else if style==3{airlock(s,d);}
            else if style==4{livingDoor(s,d);}else{prismDoor(s,d);}
            d+=2.0;
        }
        s+=2.0;
    }
    doorCrown(style);portalStyle= -1;
}
fn bakePortals(){
    var i:i64=0;while i<6{beginRest(10+i);portalMesh(i);endRest(10+i);i+=1;}
}
fn drawPortals(t:f64){
    let visibleMask=visibleRooms(chamber(eyeX,eyeZ));
    var i:i64=0;while i<doorCount{
        let g=doors[..][i];let dx=eyeX-g.x;let dz=eyeZ-g.z;
        if (visibleMask&chamberLinks[..][i])!=0 || dx*dx+dz*dz<56.0{
            transforms[0]=doorFrame(g);transforms[1]=leafPose(leaves[..][2*i],-1.0);transforms[2]=leafPose(leaves[..][2*i+1],1.0);
            var turn=g.travel*5.72;if g.style==5{turn+=t*0.39;}
            bendJoint(3,0,joint(0.0,6.394,0.0),0.0,0.0,turn);
            var count:i64=4;
            if g.style==3{
                var j:i64=0;while j<2{let u=2.0*(j as f64)-1.0;poseJoint(4+j,0,joint(0.0,0.0,0.0),joint(u*g.travel*1.31,0.0,0.0),0.0,0.0,0.0,1.0,1.0);bendJoint(6+j,1+j,joint(u*1.46,3.0,0.0),0.0,0.0,u*1.57*g.latch*g.latch*(3.0-2.0*g.latch));j+=1;}count=8;
            }
            if g.style==4{
                var j:i64=0;while j<22{let k=j%11;let parent=1+j/11;let f=(k as f64)-5.0;
                    let twist=sin(t*2.18+f*0.659)*0.076+sin(g.travel*3.141592654)*0.39;
                    bendJoint(4+j,parent,joint(3.0*(2.0*((parent-1) as f64)-1.0),0.29+0.531*(k as f64),0.0),twist,0.066*sin(t*2.37+f),twist*f*0.037);j+=1;}count=26;
            }
            if skinReady{queueSkin(10+g.style,count,0.0);}
            else{portalCPU=true;portalMesh(g.style);portalCPU=false;}
        }
        i+=1;
    }
}
fn chamber(x:f64,z:f64)->i64{
    if z>60.0{return 10;}
    if x<30.0{
        if z>23.0{return 7;}if z< -23.0{return 8;}
        if absf(x)<12.0 && absf(z)<13.0{return 6;}return 0;
    }
    if x<43.0{return 1;}
    if z>20.0{return 4;}
    if z< -20.0{if x>85.0{return 9;}return 5;}
    if x<46.0{return 1;}if x>82.0{return 3;}return 2;
}
fn portalLinks(){
    var i:i64=0;while i<doorCount{
        let g=doors[..][i];
        let a=chamber(g.x-g.s,g.z+g.c);let b=chamber(g.x+g.s,g.z-g.c);
        chamberLinks[i]=(1<<a)|(1<<b);i+=1;
    }
}
fn ziggurat(s:f64){
    var i:i64=0;while i<14{
        let y=0.276+0.557*(i as f64);
        var j:i64=0;while j<2{
            let u=3.352+0.703*(j as f64);
            let f=noise(u,y);material(0.081,0.26+0.14*f,0.693+0.15*f,0.33);
            billet(u*s,y,0.0,0.695,0.54,1.39+0.179*(j as f64),0.041);j+=1;
        }
        if i%4==1{
            gilded();box(s*3.712,y,0.0,1.47,0.133,1.731);
        }
        i+=1;
    }
    material(0.066,0.299,0.789,0.29);
    box(s*3.338,8.094,0.0,0.469,0.57,1.326);
    box(s*4.043,8.094,0.0,0.469,0.57,1.326);
    gilded();box(s*3.707,7.79,0.0,1.56,0.118,1.679);
    var d:f64= -1.0;while d<=1.0{
        i=0;while i<4{
            let y=1.428+1.93*(i as f64);
            gilded();medallion(3.71*s,y,0.834*d,0.487,14);i+=1;
        }
        d+=2.0;
    }
}
fn ogive(s:f64){
    basalt();box(3.46*s,3.0,0.0,0.85,6.0,1.29);
    var d:f64= -1.0;while d<=1.0{
        var course:i64=0;while course<3{
            let f=course as f64;let r=3.016+0.23*f;let h=5.38;
            material(0.47+f*0.05,0.424,0.372,0.136);
            tube(s*r,0.0,d*(0.667+0.143*f),s*r,h,d*(0.667+0.143*f),0.131,9);
            var i:i64=0;while i<12{
                let u=(i as f64)/12.0;let v=u+1.0/12.0;
                let x=s*r*(1.0-u*u);let a=s*r*(1.0-v*v);
                let rise=3.58+0.26*f;
                tube(x,h+rise*u,d*(0.667+0.143*f),a,h+rise*v,d*(0.667+0.143*f),0.129,8);
                if course==0{
                    timber();face(x,5.83,d*0.435,a-x,0.0,0.0,0.0,maxf(0.0,h+rise*u-5.77),0.0,0.77);
                    standardSurface();basalt();
                }
                i+=1;
            }
            course+=1;
        }
        basalt();revolve(s*3.964,0.0,d*0.379,0.39,0.27,5.93,8);
        revolve(s*3.964,5.93,d*0.379,0.34,0.015,2.073,8);
        var k:i64=0;while k<5{
            let r=0.47+0.22*(k as f64);
            gateLine(0.0,6.78,0.834*d,s*r,6.08+0.28*(k as f64),0.074);k+=1;
        }
        d+=2.0;
    }
}
fn carapace(s:f64){
    var d:f64= -1.0;while d<=1.0{
        var j:i64=0;while j<3{
            let f=j as f64;let radius=3.231+0.323*f;var i:i64=0;
            while i<17{
                let a= -1.24+(i as f64)*0.165;let b=a+0.165;
                let x=radius*s*cos(a);let y=3.17+3.983*sin(a);let z=d*(0.485+0.21*sin(a*4.0+f));
                let u=radius*s*cos(b);let v=3.17+3.983*sin(b);let w=d*(0.485+0.21*sin(b*4.0+f));
                material(0.216+0.065*f,0.156+f*0.043,0.235+0.104*f,-0.61);
                tube(x,y,z,u,v,w,0.199-0.032*f,8);
                if j==2 && i%2==0{material(0.089,1.68,1.314,0.04);oval(x,y,z,0.147,0.223,0.134,s*0.074,0.0,7);}
                i+=1;
            }
            j+=1;
        }
        d+=2.0;
    }
}
fn pressureFrame(s:f64){
    steel();billet(3.38*s,3.0,0.0,0.81,6.37,0.912,0.229);
    var d:f64= -1.0;while d<=1.0{
        bronze();tube(s*3.37,0.21,d*0.59,s*3.37,5.771,d*0.59,0.134,8);
        var k:i64=0;while k<4{
            let h=0.517+1.65*(k as f64);
            iron();billet(s*3.37,h,d*0.58,0.923,0.35,0.444,0.078);
            ember();box(s*3.37,h,d*0.818,0.516,0.059,0.047);k+=1;
        }
        steel();tube(3.232*s,4.899,d*0.489,2.22*s,6.16,d*0.489,0.19,7);
        d+=2.0;
    }
}
fn doorCrown(style:i64){
    bindRigid(0);
    if style==1{
        var d:f64= -1.0;while d<=1.0{
            bronze();forgedLoop(0.0,7.135,0.912*d,0.0,0.857,0.857,0.078,24,6);
            medallion(0.0,7.135,d*0.961,0.816,18);d+=2.0;
        }
        return;
    }
    if style==4{
        material(0.221,0.114,0.31,-0.61);oval(0.0,6.31,0.0,2.344,0.732,0.546,0.0,0.1,14);
        return;
    }
    basalt();billet(0.0,6.419,0.0,7.547,0.814,1.23,0.128);
    if style==0{
        gilded();box(0.0,6.77,0.0,6.3,0.143,1.416);
        var j:i64= -3;while j<=3{material(0.068,0.244,0.58,0.286);box(0.819*(j as f64),7.111,0.0,0.49,0.626,1.13);j+=1;}
    }
    if style==2{
        material(0.48,0.271,0.194,0.132);box(0.0,8.985,0.0,8.364,5.984,1.239);
        var d:f64= -1.0;while d<=1.0{
            gilded();medallion(0.0,7.26,0.723*d,0.756,22);
            var j:i64=0;while j<11{
                let f=j as f64;var s:f64= -1.0;while s<=1.0{
                    tube(s*(0.39+f*0.251),7.62,d*0.707,s*(0.82+f*0.292),6.69+f*0.09,d*0.717,0.106,6);s+=2.0;
                }
                j+=1;
            }
            d+=2.0;
        }
        gilded();box(0.0,8.36,0.0,8.675,0.145,1.581);return;
    }
    if style==3{
        var s:f64= -1.0;while s<=1.0{
            bindRigid(0);iron();tube(s*1.72,6.369,-0.691,s*3.56,6.369,-0.691,0.223,8);
            bindRigid(4+(ifSide(s)));gilded();tube(s*0.282,6.369,-0.691,s*2.15,6.369,-0.691,0.115,8);
            s+=2.0;
        }
    }
    bindRigid(3);gilded();medallion(0.0,6.394,-0.709,0.351,13);medallion(0.0,6.394,0.709,0.351,13);
}
fn ifSide(s:f64)->i64{if s<0.0{return 0;}return 1;}
