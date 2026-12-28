fn bedFrame(){
    timber();panelBlock(2.87,30.23,-0.41,2.13,0.46,3.54,0.26);
    panelBlock(2.87,30.78,1.395,2.18,1.56,0.133,0.18);
    textile(0.91,0.86,0.78);panelBlock(2.87,30.65,-0.41,2.06,0.398,3.43,0.17);
    cushion(joint(2.382,30.989,0.966),joint(0.477,0.14,0.35),0.38);
    cushion(joint(3.354,30.999,0.948),joint(0.48,0.15,0.36),2.64);
    standardSurface();
}
fn coverSample(i:i64,j:i64,t:f64,distortion:f64)->Joint{
    let x=((i as f64)-30.0)*0.055;
    let z= -2.645+(j as f64)*0.055;
    let ridge=sin(5.9*z+1.84*sin(x*3.0));
    let roll=sin(11.8*x-2.7*z);
    let fold=sin(21.3*x+3.1*sin(3.0*z))*cos(4.0*z);
    let ripple=0.043*ridge+0.025*roll+0.017*fold;
    let rise=distortion*0.31*sin(t*3.08+z*2.35)*cos(x*1.6);
    // Keep a minimum layer of batting above the support during the warp.
    let lift=ripple+rise+0.04;
    let loft=0.076+0.5*(lift+sqrt(lift*lift+0.0009));
    let flare=0.074+0.046*sin(14.1*z+3.2*x)+0.026*sin(22.7*x-6.1*z);
    let p=drapeOver(joint(x,30.849+loft,z),1.03,-2.125,0.15,flare);
    return joint(p.x+2.87,p.y,p.z);
}
fn bedding(stream:f32[:],paged:bool,t:f64){
    var p:Joint[192];var cache:f32[1024];
    var j:i64=0;while j<=60{
        var i:i64=0;
        if j<=59{
            while i<=60{p[(j%3)*64+i]=coverSample(i,j,t,nightmare);i+=1;}
        }
        if j>0{
            let row=j-1;i=0;
            let a=((row+1)%2)*64;let b=(row%2)*64;
            while i<=60{
                let normal=patchNormal(p[..],row,i,60,59);
                clothSample(cache[..],b+i,p[..][(row%3)*64+i],normal,1.0,-1.0);i+=1;
            }
            if row>0{
                var color=joint(0.42,0.51,0.55);
                if row>=55{color=joint(0.62,0.66,0.675);}
                if row==56 || row==58{color=joint(0.203,0.284,0.31);}
                i=1;while i<=60{clothCell(stream,paged,((row-1)*60+i-1)*6,cache[..],a+i,b+i,color);i+=1;}
            }
        }
        j+=1;
    }
}
fn deskLight(){
    let x= -1.42;let z=1.19;
    bronze();revolve(x,30.858,z,0.241,0.198,0.062,32);
    iron();revolve(x,30.92,z,0.195,0.045,0.06,32);
    bronze();revolve(x,30.98,z,0.032,0.02,0.996,24);
    pleatedShade();
    bronze();revolve(x,31.608,z,0.44,0.436,0.021,48);
    revolve(x,31.936,z,0.32,0.129,0.04,48);
    iron();revolve(x,31.976,z,0.129,0.065,0.053,24);
    material(2.82,1.57,0.69,0.015);oval(x,31.605,z,0.139,0.067,0.139,0.0,0.0,20);
    var i:i64=0;while i<14{
        let a=(i as f64)*0.046;
        let x0=x+0.18*sin(a*7.0);let x1=x+0.18*sin((a+0.046)*7.0);
        iron();beam(x0,30.88,z+a,x1,30.88,z+a+0.046,0.009);i+=1;
    }
}
fn coffee(){
    let x=0.849;let z=0.93;
    material(0.8,0.72,0.63,0.113);revolve(x,30.858,z,0.085,0.093,0.027,32);
    revolve(x,30.885,z,0.093,0.116,0.255,32);
    revolve(x,31.14,z,0.117,0.101,0.007,32);
    material(0.094,0.044,0.015,0.12);revolve(x,31.127,z,0.104,0.0,0.001,32);
    material(0.78,0.698,0.598,0.123);
    var i:i64=0;while i<16{
        let a= -1.571+0.19635*(i as f64);
        beam(x+0.096+0.092*cos(a),31.026+0.088*sin(a),z,x+0.096+0.092*cos(a+0.19635),31.026+0.088*sin(a+0.19635),z,0.015);
        i+=1;
    }
    iron();box(1.09,30.877,1.34,0.478,0.039,0.57);
    material(0.76,0.68,0.51,0.11);box(1.09,30.908,1.34,0.455,0.028,0.547);
    i=0;while i<10{iron();box(1.13,30.925,1.12+0.044*(i as f64),0.266,0.002,0.004);i+=1;}
    bronze();box(1.33,30.928,1.371,0.018,0.017,0.421);
}
fn laptopBody(){
    iron();panelBlock(-0.34,31.318,1.71,1.341,0.864,0.052,0.054);
    steel();panelBlock(-0.34,30.883,1.29,1.339,0.04,0.842,0.072);
    iron();panelBlock(-0.34,30.904,1.435,1.201,0.009,0.431,0.072);
    var row:i64=0;while row<5{
        var col:i64=0;while col<14{
            let x= -0.886+0.082*(col as f64)+0.006*(row as f64);let z=1.269+0.08*(row as f64);
            material(0.09,0.112,0.12,0.185);box(x,30.919,z,0.071,0.017,0.069);
            material(0.82,0.891,0.913,0.08);box(x-0.013,30.929,z,0.018,0.002,0.006);col+=1;
        }
        row+=1;
    }
    material(0.15,0.17,0.19,0.29);box(-0.34,30.908,1.05,0.436,0.006,0.237);
    material(0.39,0.93,1.63,0.01);box(-0.341,31.721,1.677,0.012,0.012,0.002);
    iron();box(0.37,30.917,0.806,0.214,0.046,0.409);
}
fn laptop(t:f64){
    bedsideClock(t);
    if film==2{luminous(0.064,0.45,0.96);}else{material(0.059,0.171,0.31,0.069);}
    box(0.37,30.944,0.806,0.193,0.012,0.343);standardSurface();
    if film==2{
        var k:i64=0;while k<3{material(0.17,0.34,0.38,0.05);box(0.37,30.952,0.789+0.03*(k as f64),0.114,0.001,0.009);k+=1;}
    }
}
fn bookcase(){
    timber();box(-3.13,31.26,2.43,1.7,2.49,0.074);
    box(-3.933,31.26,2.236,0.076,2.49,0.48);box(-2.324,31.26,2.236,0.076,2.49,0.48);
    var i:i64=0;while i<=4{
        let h=30.09+(i as f64)*0.593;
        timber();box(-3.13,h,2.21,1.65,0.068,0.49);
        if i<4{
            var j:i64=0;var x:f64= -3.87;
            while j<13 && x< -2.52{
                let n=noise(i as f64,j as f64);let size=0.066+0.079*noise(n,0.3);
                let high=0.276+0.252*n;let z=2.137-0.032*n;
                textile(0.16+0.37*n,0.22+0.21*noise(n,4.0),0.26+0.22*(1.0-n));
                box(x+0.5*size,h+0.034+0.5*high,z,size-0.007,high,0.33);
                standardSurface();bronze();box(x+0.5*size,h+0.079,z-0.167,size-0.012,0.011,0.009);
                box(x+0.5*size,h+high-0.058,z-0.168,size*0.688,0.028,0.009);
                j+=1;x+=size;
            }
        }
        i+=1;
    }
    standardSurface();
}
var pinnedDrapes:bool=true;
fn windowPanel(side:f64)->HangingPanel{
    return HangingPanel{rail:joint(1.59*side,33.535,3.03),width:side*1.333,drop:3.34,folds:6,depth:0.083,phase:side*1.79};
}
fn curtainRail(){
    var s:f64= -1.0;while s<=1.0{
        let sheet=windowPanel(s);
        var k:i64=0;while k<=sheet.folds{
            let x=sheet.rail.x+sheet.width*(k as f64)/(sheet.folds as f64);
            bronze();forgedLoop(x,33.6,3.03,1.570796327,0.049,0.065,0.008,12,5);
            steel();box(x,33.522,3.03,0.026,0.037,0.021);k+=1;
        }
        s+=2.0;
    }
    bronze();var k:i64=0;while k<32{
        let x= -3.2+0.2*(k as f64);tube(x,33.6,3.03,x+0.2,33.6,3.03,0.024,12);k+=1;
    }
}
fn outside(t:f64){
    let dawn=film==2;
    distantBuildings(dawn);
    var i:i64= -10;
    while i<11{
        let a=i as f64;let b=noise(a,6.0);let h=1.88+b*4.33;let z=9.0+3.17*noise(a,2.0);
        material(0.122,0.145,0.213,0.29);box(a*1.21,27.46+h*0.5,z,1.194,h,1.04);
        var j:i64=0;while j<8{
            var k:i64= -1;while k<=1{
                if noise(a*41.0+(j as f64),k as f64)>0.42 && (j as f64)*0.46<h-0.32{
                    luminous(0.52+1.01*b,0.29+0.41*b,0.13+0.29*b);box(a*1.21+(k as f64)*0.31,27.703+(j as f64)*0.46,z-0.537,0.165,0.219,0.026);standardSurface();
                }
                k+=1;
            }
            j+=1;
        }
        i+=1;
    }
    if pinnedDrapes{placeFabric(1);placeFabric(2);}else{
        var side:f64= -1.0;while side<=1.0{
            textile(0.251,0.288,0.339);
            var j:i64=0;
            while j<31{
                let a=(j as f64)*0.043;let b=a+0.043;
                let f=0.074*sin(24.0*a+t*0.43);let g=0.074*sin(24.0*b+t*0.43);
                let u=side*(1.59+a);let v=side*(1.59+b);
                face(u,30.26+f,3.07+f,v-u,g-f,g-f,0.0,3.332,0.0,0.77+f*2.7);
                j+=1;
            }
            standardSurface();side+=2.0;
        }
        iron();box(0.0,33.6,3.03,6.4,0.045,0.046);
    }
    i= -3;while i<4{steel();box((i as f64)*0.713,31.93,3.5,0.055,2.51,0.094);i+=1;}
    material(0.59,0.55,0.49,0.215);box(0.0,30.723,3.41,4.65,0.144,0.392);
    i=0;while i<8{
        let yy=33.03-(i as f64)*0.076;
        steel();box(0.0,yy,3.31,4.27,0.023,0.114);i+=1;
    }
}
fn cityRoom(t:f64){
    sceneTime=t;sceneBend=nightmare*0.72;
    beginFabric();
    interiorPass=true;floatAt(matrix+108,-1.0);if film==2{floatAt(matrix+108,-2.0);}
    if skinReady && warpCache{queueWarp(28);}else{roomFloor();}
    // Keep the luminous sky visible to camera and reflection rays only.
    skyWindow(film==2);
    casterSkip=countV-staticCount;
    if skinReady && warpCache{queueWarp(29);}else{roomWalls();}
    outside(t);
    if skinReady && warpCache{queueWarp(30);}else{bookcase();bedFrame();}
    placeFabric(0);
    if skinReady && warpCache{queueWarp(31);}else{deskObjects();}
    laptop(t);rugAndPrints(t);
    finishFabric();
    roomLight(t);
}
fn roomFloor(){
    material(0.288,0.159,0.095,0.2);box(0.0,29.88,0.0,10.0,0.2,10.0);
    var i:i64= -13;
    while i<14{
        var j:i64= -3;while j<3{
            let k=noise(i as f64,j as f64);timber();material(0.35+0.18*k,0.214+0.085*k,0.107+0.072*k,0.14);
            box((i as f64)*0.335,29.985,1.71*(j as f64)+0.855*((i%2) as f64),0.331,0.036,1.705);
            j+=1;
        }
        i+=1;
    }
    standardSurface();material(0.62,0.604,0.557,0.137);
}
fn roomWalls(){
    if pinnedDrapes{curtainRail();}
    standardSurface();material(0.62,0.604,0.557,0.137);
    // Both wall skins cast shadows. Continue the soffit past the interior
    // faces so a biased shadow sample cannot see daylight at the join.
    dividedFace(joint(-4.3,33.775,-5.0),joint(8.6/28.0,0.0,0.0),joint(0.0,0.0,8.75/28.0),28,28,0.38);
    dividedFace(joint(-4.3,33.92,-5.0),joint(8.6/28.0,0.0,0.0),joint(0.0,0.0,8.75/28.0),28,28,0.38);
    var s:f64= -1.0;while s<=1.0{
        dividedFace(joint(s*4.21,29.88,-5.0),joint(0.0,0.0,8.75/28.0),joint(0.0,3.99/16.0,0.0),28,16,0.86);
        dividedFace(joint(s*4.36,29.88,-5.0),joint(0.0,0.0,8.75/28.0),joint(0.0,3.99/16.0,0.0),28,16,0.86);
        s+=2.0;
    }
    let reveal=joint(0.0,0.0,0.14);
    var edge:f64= -1.0;while edge<=1.0{
        dividedFace(joint(2.14*edge,30.727,3.61),joint(0.0,2.413/13.0,0.0),reveal,13,1,0.81);
        var y=30.727;if edge>0.0{y=33.14;}
        dividedFace(joint(-2.14,y,3.61),joint(4.28/16.0,0.0,0.0),reveal,16,1,0.86);edge+=2.0;
    }
    var layer:i64=0;while layer<2{
        let z=3.61+0.14*(layer as f64);
        panelGrid(-4.3,30.0,z,8.6,0.727,28,5);panelGrid(-4.3,33.14,z,8.6,0.73,28,4);
        panelGrid(-4.3,30.727,z,2.16,2.413,9,13);panelGrid(2.14,30.727,z,2.16,2.413,9,13);
        layer+=1;
    }
}
fn deskObjects(){
    desk();standardSurface();deskLight();coffee();laptopBody();
}
fn bakeInterior(){
    beginRest(28);bindRigid(0);roomFloor();endRest(28);
    beginRest(29);bindRigid(0);roomWalls();endRest(29);
    beginRest(30);bindRigid(0);bookcase();bedFrame();endRest(30);
    beginRest(31);bindRigid(0);deskObjects();endRest(31);
}
fn roomLight(t:f64){
    if areaPipe!=0{
        let center=scenePosition(0.0,31.93,3.78);
        let u=vectorTo(center,scenePosition(2.12,31.93,3.78));
        let v=vectorTo(center,scenePosition(0.0,30.81,3.78));
        var sky=joint(0.32+nightmare*1.35,0.51,1.12+nightmare*0.25);
        if film==2{sky=joint(3.84,2.52,1.88);}
        setAreaLight(center,u,v,sky);
    }
    let lamp=scenePosition(-1.42,31.495,1.115);sceneBend=0.0;
    setEmitter(lamp.x,lamp.y,lamp.z,1.95+0.63*nightmare*sin(t*5.0));
    if nightmare>0.38{
        var i:i64=0;while i<3{
            let a=(i as f64)-1.0;
            flock[i]=Hunter{x:a*1.42+sin(t)*0.19,y:31.65+0.14*cos(t*4.0+a),z:5.7-3.24*nightmare,c:1.0,s:0.0,hp:3,wait:0.0,dive:0.0,cry:0.0,flash:0.0,tx:0.0,tz:0.0};
            pelican(i,t);i+=1;
        }
        flame(-0.32,30.94,1.42,0.51,1.45*nightmare,0.19);
        flame(1.08,30.61,2.2,0.64,1.83*nightmare,0.32);
    }
}
fn rugAndPrints(t:f64){
    textile(0.21,0.207,0.271);box(-0.49,30.023,-0.58,4.81,0.032,2.52);
    var k:i64=0;
    while k<5{
        let d=(k as f64)*0.043;
        textile(0.57,0.348,0.195);
        if k%2==1{textile(0.191,0.24,0.31);}
        var side:f64= -1.0;while side<=1.0{
            box(-0.49,30.044,-0.58+side*(1.215-d),4.73-2.0*d,0.007,0.026);
            box(-0.49+side*(2.364-d),30.044,-0.58,0.026,0.007,2.42-2.0*d);
            side+=2.0;
        }
        k+=1;
    }
    standardSurface();
    timber();box(3.43,32.14,3.54,1.016,1.313,0.053);
    standardSurface();material(0.77,0.713,0.558,0.14);box(3.43,32.14,3.496,0.913,1.218,0.036);
    material(0.117,0.154,0.204,0.23);box(3.43,32.14,3.461,0.802,1.099,0.012);
    material(1.09,0.414,0.084,0.082);oval(3.43,32.29,3.444,0.268,0.268,0.011,0.0,0.0,28);
    k=0;while k<11{
        let a=(k as f64)*0.071;
        material(0.169,0.223,0.275,0.31);
        box(3.073+a,31.87,3.417,0.057,0.52+0.239*sin(a*8.6),0.016);k+=1;
    }
    k=0;while k<142{
        let f=k as f64;
        let x= -1.24+0.82*sin(f*38.1+t*0.17);
        let y=31.28+0.346*sin(f*1.34+t*0.49);
        let z=1.07+0.536*cos(f*0.553+t*0.2);
        let r=0.0026+0.0016*sin(f*7.9);
        material(0.946,0.67,0.324,0.0);meshTriangle(x,y,z,x+r,y,z,x,y+r,z+r);k+=1;
    }
}

fn shadePoint(a:f64,u:f64,tone:f64){
    let flute=0.009*cos(a*48.0);
    let r=0.427-0.119*u+flute;
    let glow=tone*(1.0-0.64*u);
    luminous(0.69*glow,0.327*glow,0.092*glow);
    point(-1.42+r*cos(a),31.623+u*0.313,1.19+r*sin(a),a,u,1.0);
}
fn pleatedShade(){
    var i:i64=0;while i<96{
        let a=6.283185307*(i as f64)/96.0;let b=a+6.283185307/96.0;
        var tone=0.72;if i%2==0{tone=1.0;}
        shadePoint(a,0.0,tone);shadePoint(a,1.0,tone);shadePoint(b,0.0,tone);
        shadePoint(b,0.0,tone);shadePoint(a,1.0,tone);shadePoint(b,1.0,tone);i+=1;
    }
    standardSurface();
}
fn desk(){
    timber();panelBlock(-0.2,30.79,1.25,3.76,0.14,1.54,0.124);
    material(0.39,0.194,0.082,0.139);panelBlock(-0.2,30.794,0.475,3.74,0.066,0.028,0.105);
    var s:f64= -1.0;while s<=1.0{
        let x= -0.2+s*1.536;
        timber();panelBlock(x,30.389,1.304,0.59,0.682,1.246,0.171);
        var i:i64=0;while i<3{
            let y=30.177+(i as f64)*0.212;
            timber();material(0.51-0.023*(i as f64),0.283,0.139,0.146);
            panelBlock(x,y,0.669,0.556,0.195,0.048,0.118);
            standardSurface();bronze();tube(x-0.091,y,0.612,x+0.091,y,0.612,0.012,8);
            tube(x-0.078,y,0.646,x-0.078,y,0.61,0.013,8);
            tube(x+0.078,y,0.646,x+0.078,y,0.61,0.013,8);i+=1;
        }
        s+=2.0;
    }
    standardSurface();
}
fn displayDigit(x:f64,segments:i64){
    var i:i64=0;while i<7{
        if (segments&(1<<i))!=0{
            if i==0 || i==3 || i==6{
                var y=31.325;if i==0{y+=0.132;}if i==3{y-=0.132;}
                panelGrid(x-0.052,y-0.008,1.669,0.104,0.016,3,1);
            }else{
                var u=x+0.061;if i==4 || i==5{u=x-0.061;}
                var v=31.336;if i==2 || i==4{v-=0.132;}
                panelGrid(u-0.008,v,1.669,0.016,0.11,1,3);
            }
        }
        i+=1;
    }
}
fn bedsideClock(t:f64){
    var j:i64=0;while j<18{
        let y=30.942+(j as f64)*0.0419;let v=(j as f64)/18.0;
        let pulse=nightmare*(0.78+0.44*sin(9.3*t+v*6.28));
        luminous(0.004+0.196*pulse,0.012+0.023*v,0.049+0.28*pulse+0.038*v);
        panelGrid(-0.968,y,1.677,1.256,0.0419,24,1);j+=1;
    }
    luminous(0.236+nightmare,0.814,1.429);
    displayDigit(-0.64,63);displayDigit(-0.46,79);displayDigit(-0.22,6);
    if film==2{displayDigit(-0.04,127);}else{displayDigit(-0.04,7);}
    panelGrid(-0.353,31.25,1.669,0.026,0.026,1,1);
    panelGrid(-0.353,31.373,1.669,0.026,0.026,1,1);
    luminous(0.036,0.212,0.447);
    panelGrid(-0.817,31.049,1.669,0.954,0.005,20,1);
    standardSurface();
}
fn skylinePoint(x:f64,y:f64,dawn:bool){
    let u=sat01((y-30.0)/9.0);
    let halo=1.0/(1.0+0.042*(x+2.6)*(x+2.6)+0.39*(y-31.0)*(y-31.0));
    if dawn{
        luminous(0.093+(1.0-u)*0.39+halo*1.17,0.158+(1.0-u)*0.106+0.47*halo,0.254+u*0.104+0.06*halo);
    }else{
        luminous(0.013+0.048*halo+nightmare*0.74,0.027+0.049*halo,0.076+0.056*halo+nightmare*0.13);
    }
    point(x,y,18.0,0.0,0.0,1.0);
}
fn skyWindow(dawn:bool){
    var i:i64= -15;while i<15{
        let x=i as f64;var j:i64=0;while j<18{
            let y=25.0+(j as f64);
            skylinePoint(x,y,dawn);skylinePoint(x+1.0,y,dawn);skylinePoint(x,y+1.0,dawn);
            skylinePoint(x,y+1.0,dawn);skylinePoint(x+1.0,y,dawn);skylinePoint(x+1.0,y+1.0,dawn);
            j+=1;
        }
        i+=1;
    }
    standardSurface();
}
fn distantBuildings(dawn:bool){
    var i:i64= -12;while i<=12{
        let a=i as f64;let x=a*0.93;let z=14.32+0.94*noise(a,7.61);
        let roof=31.18+2.52*noise(a,0.924);
        if dawn{luminous(0.131,0.102,0.144);}else{luminous(0.019,0.028,0.054);}
        box(x,roof-2.0,z,0.9,4.0,0.82);box(x-0.09,roof+0.096,z,0.53,0.194,0.381);
        standardSurface();
        if i%3==0{
            iron();tube(x,roof,z,x,roof+0.97,z,0.019,6);
            luminous(0.94,0.037,0.008);box(x,roof+0.973,z,0.053,0.051,0.051);standardSurface();
        }
        var k:i64=0;while k<5{
            let y=roof-0.24-(k as f64)*0.46;
            if noise(a,y)>0.42{luminous(0.368,0.218,0.128);face(x-0.28,y,z-0.416,0.37,0.0,0.0,0.0,0.128,0.0,1.0);standardSurface();}
            k+=1;
        }
        i+=1;
    }
}

// These three jobs share the pose workers with the bath visitors. Their
// scene parameters remain immutable until the join before roomLight.
var parallelFabric:bool=true;var fabricLanes:i64=0;var fabricJobs:i64=0;
fn fabricSize(id:i64)->i64{if id==0{return 59*60*6;}return 24*60*6;}
fn buildFabric(stream:f32[:],id:i64,paged:bool){
    if (paged && stream.len!=49152) || (!paged && stream.len!=fabricSize(id)*12){finish(242);}
    if id==0{bedding(stream,paged,sceneTime);return;}
    var side:f64= -1.0;if id==2{side=1.0;}
    hangingSheet(stream,paged,windowPanel(side),60,24,sceneTime,0.29+0.68*nightmare,joint(0.465,0.506,0.562));
}
fn beginFabric(){
    fabricLanes=0;if !parallelFabric || rigPending{return;}
    fabricLanes=rigWorkers;if !pinnedDrapes && fabricLanes>1{fabricLanes=1;}
    var i:i64=0;while i<fabricLanes{
        let lane=rigMail+256*i;
        poseCounts[8+i*poseStride]=fabricSize(i);put(lane+80,2);sem_post(addr(lane));i+=1;
    }
    fabricJobs+=fabricLanes;
}
fn placeFabric(id:i64){
    flushMesh();
    if id<fabricLanes{
        reservePose(id);sem_post(addr(rigMail+256*id));
    }else{
        buildFabric(data[..],id,true);
        uploadSerialPose(data[..(fabricSize(id)%4096)*12]);
    }
}
fn finishFabric(){
    var i:i64=0;while i<fabricLanes{waitSignal(rigMail+256*i+32);i+=1;}
    fabricLanes=0;
}
