fn noise(a:f64,b:f64)->f64 {
    let v=sin(a*25.17+b*81.3)*15317.29;
    return v-floor(v);
}
fn steel(){material(0.23,0.2,0.21,0.46);}
fn iron(){material(0.115,0.1,0.135,0.39);}
fn ember(){material(1.6,0.225,0.024,0.17);}
fn gold(){material(1.7,0.85,0.17,0.12);}
fn stone(x:f64,y:f64,z:f64){
    let a=absf(absf(x)-4.5);let b=absf(absf(z)-4.5);
    let lamp=1.5/(1.0+a*a+b*b+(y-2.7)*(y-2.7));
    let lava=1.0/(1.0+absf(absf(x)-3.5)+absf(y));
    let g=(0.24+noise(x+y,z-y)*0.16)/(1.0+0.09*y);
    let warm=lamp+lava;
    material(g+warm*0.71,g*0.88+warm*0.13,g*0.98+warm*0.03,0.53);
}
fn pillar(x:f64,z:f64){
    steel();solidBox(x,4.0,z,1.48,8.0,1.48);
    var i:i64=0;
    while i<9 {
        let y=0.45+(i as f64)*0.89;
        stone(x,y,z);box(x,y,z,1.55,0.84,1.55);
        i+=1;
    }
    iron();box(x,0.38,z,1.89,0.76,1.89);box(x,7.4,z,1.91,1.16,1.91);
    steel();box(x,0.73,z,1.96,0.15,1.96);box(x,6.89,z,1.98,0.18,1.98);
    var side:f64=-1.0;
    while side<=1.0 {
        iron();billet(x,3.8,z+side*0.81,0.61,5.9,0.14,0.136);
        ember();box(x,3.73,z+side*0.90,0.21,4.92,0.06);
        gold();box(x,3.73,z+side*0.94,0.078,4.68,0.02);
        iron();box(x+side*0.8,3.8,z,0.13,5.9,0.52);
        ember();box(x+side*0.88,3.7,z,0.06,4.91,0.17);
        side+=2.0;
    }
    i=0;
    while i<4{
        let y=1.05+(i as f64)*1.74;
        steel();box(x,y,z,1.93,0.31,1.94);
        iron();box(x,y,z,1.95,0.13,1.96);
        i+=1;
    }
}
fn ring(z:f64,r:f64,w:f64){
    var i:i64=0;
    while i<32{
        let a=(i as f64)*0.19634954;let b=a+0.185;
        face(r*cos(a),3.7+r*sin(a),z,r*(cos(b)-cos(a)),r*(sin(b)-sin(a)),0.0,w*cos(a),w*sin(a),0.0,1.0);
        i+=1;
    }
}
fn foundry(){
    installPortals();
    surfaceMode=10.0;density=1.0;
    point(-1.0,-1.0,0.0,0.0,0.0,1.0);point(3.0,-1.0,0.0,2.0,0.0,1.0);point(-1.0,3.0,0.0,0.0,2.0,1.0);
    surfaceMode=0.0;density=18.0;
    iron();
    solidBox(0.0,-0.73,0.0,24.0,0.5,26.0);
    var side:f64=-1.0;
    while side<=1.0 {
        iron();
        solidBox(side*12.0,5.5,0.0,0.5,11.0,12.0);
        solidBox(side*12.0,5.5,11.75,0.5,11.0,2.5);solidBox(side*12.0,5.5,-11.75,0.5,11.0,2.5);
        solidBox(side*12.0,8.5,0.0,0.5,5.0,26.0);
        if side>0.0{solidBox(0.0,5.5,13.0,24.0,11.0,0.5);}else{
            solidBox(-8.0,5.5,-13.0,8.0,11.0,0.5);solidBox(8.0,5.5,-13.0,8.0,11.0,0.5);
            solidBox(0.0,8.7,-13.0,8.0,4.6,0.5);
        }
        solidBox(side*8.15,-0.21,0.0,7.7,0.4,26.0);
        solidBox(side*8.15,0.46,0.0,7.7,0.92,5.0);
        var j:i64=0;
        while j<4 {
            steel();
            let y=0.23*((j+1) as f64);
            solidBox(side*8.15,y*0.5,3.9-0.4*(j as f64),7.7,y,0.4);
            solidBox(side*8.15,y*0.5,-3.9+0.4*(j as f64),7.7,y,0.4);
            j+=1;
        }
        var k:i64=0;
        while k<17{
            let y=0.34+(k as f64)*0.67;
            var t:i64=-10;
            while t<10 {
                let x=(t as f64)*1.39+0.67*((k%2) as f64);
                if side>0.0 || absf(x)>4.47 || y>6.8{stone(x,y,side*12.5);box(x,y,side*12.62,1.36,0.64,0.28);}
                if absf(x)<5.4 || absf(x)>11.15 || y>6.4 {stone(side*11.5,y,x);box(side*11.62,y,x,0.28,0.64,1.36);}
                t+=1;
            }
            k+=1;
        }
        pillar(side*5.45,5.0);pillar(side*5.45,-5.0);
        pillar(side*9.5,5.0);pillar(side*9.5,-5.0);
        steel();solidBox(side*7.48,3.4,0.0,0.62,6.8,4.8);
        ember();box(side*7.12,3.3,0.0,0.12,0.08,4.8);
        iron();box(side*5.45,7.25,0.0,1.86,1.38,26.0);
        ember();box(side*4.49,6.92,0.0,0.08,0.11,26.0);
        iron();box(side*3.49,-0.27,0.0,1.68,0.12,25.9);
        surfaceMode=2.0;ember();box(side*3.49,-0.16,0.0,1.68,0.12,25.9);surfaceMode=0.0;
        steel();box(side*2.67,0.0,0.0,0.19,0.14,25.9);
        ember();box(side*2.56,0.062,0.0,0.04,0.02,25.9);
        k=0;
        while k<24 {
            let z=(k as f64)*1.1-12.65;
            steel();box(side*3.5,0.005,z,1.73,0.12,0.088);
            k+=1;
        }
        k=0;
        while k<5{
            let x=side*(5.0+1.42*(k as f64));
            iron();box(x,4.0,12.12,1.16,8.0,0.62);
            ember();box(x,4.0,11.76,0.31,7.98,0.11);
            k+=1;
        }
        side+=2.0;
    }
    iron();solidBox(0.0,-0.2,0.0,5.4,0.38,26.0);
    var a:i64=-9;
    while a<9{
        let x=(a as f64)*1.34+0.67;
        var b:i64=-10;
        while b<10{
            let z=(b as f64)*1.3+0.65;
            if absf(x)<2.7 || absf(x)>4.3{
                stone(x,0.0,z);box(x,-0.051,z,1.314,0.102,1.272);
            }
            b+=1;
        }
        a+=1;
    }
    var i:i64=-3;
    while i<=3{
        let z=(i as f64)*3.65;
        iron();box(0.0,10.75,z,23.5,0.49,0.72);
        steel();box(0.0,10.46,z,23.5,0.14,0.87);
        ember();box(0.0,10.37,z,5.5,0.06,0.12);
        i+=1;
    }
    iron();box(0.0,3.7,12.14,8.9,7.4,0.48);
    steel();ring(11.8,2.4,1.12);ember();ring(11.7,2.51,0.35);gold();ring(11.6,2.57,0.08);
    ember();ring(11.5,3.29,0.06);
    i=-5;
    while i<=5{
        let x=(i as f64)*0.34;
        steel();box(x,3.7,11.58,0.22,3.3-absf(x),0.16);
        ember();box(x,3.7,11.46,0.065,2.86-absf(x),0.12);
        i+=1;
    }
    iron();solidBox(0.0,0.09,0.0,4.1,0.18,3.9);
    ember();box(0.0,0.14,0.0,4.14,0.052,3.94);
    steel();solidBox(0.0,0.24,0.0,3.73,0.12,3.62);
    sanctuary();hearth();annex();inscriptions();journeySigns();serviceDetail();garden();bigTop();dome(true);if dockPanels{installDocks();}casterEnd=countV;roof();dome(false);flushMesh();staticCount=countV;
}
// Bake warm spill into the individual cast iron plates.
fn hearth(){
    var i:i64=-10;
    while i<10 {
        var j:i64=-10;
        while j<10 {
            let x=((i as f64)+0.5)*0.182;
            let z=((j as f64)+0.5)*0.176;
            let r=sqrt(x*x+z*z);
            let fire=0.83/(1.0+14.0*(r-1.26)*(r-1.26));
            let base=0.11+noise(x,z)*0.07;
            material(base+fire,base+fire*0.24,base+fire*0.05,0.44);
            face(x-0.09,0.302,z-0.087,0.18,0.0,0.0,0.0,0.0,0.174,1.0);
            j+=1;
        }
        i+=1;
    }
}
// Vault ribs and wheel segments share an extruded sector mesh.
fn sector(x:f64,y:f64,z:f64,r:f64,thickness:f64,depth:f64,a:f64,b:f64){
    let u=cos(a);let v=sin(a);let s=cos(b);let t=sin(b);let k=r+thickness;
    let ax=x+r*u;let ay=y+r*v;let bx=x+r*s;let by=y+r*t;
    let cx=x+k*u;let cy=y+k*v;let dx=x+k*s;let dy=y+k*t;
    meshTriangle(ax,ay,z,bx,by,z,cx,cy,z);
    meshTriangle(cx,cy,z,bx,by,z,dx,dy,z);
    face(ax,ay,z,bx-ax,by-ay,0.0,0.0,0.0,depth,0.5);
    face(cx,cy,z,dx-cx,dy-cy,0.0,0.0,0.0,depth,0.96);
    face(ax,ay,z,cx-ax,cy-ay,0.0,0.0,0.0,depth,0.63);
    face(bx,by,z,dx-bx,dy-by,0.0,0.0,0.0,depth,0.58);
    meshTriangle(ax,ay,z+depth,cx,cy,z+depth,bx,by,z+depth);
    meshTriangle(cx,cy,z+depth,dx,dy,z+depth,bx,by,z+depth);
}
fn bronze(){material(0.52,0.291,0.128,0.43);}
fn vault(z:f64){
    var i:i64=0;
    while i<28{
        let a=(i as f64)*0.1121997376;
        steel();sector(0.0,3.8,z,4.59,0.98,0.69,a,a+0.111);
        bronze();sector(0.0,3.8,z-0.09,4.58,0.14,0.87,a,a+0.1105);
        iron();sector(0.0,3.8,z-0.055,4.86,0.41,0.8,a,a+0.107);
        ember();sector(0.0,3.8,z-0.071,4.96,0.037,0.02,a+0.012,a+0.095);
        if i%2==0{bronze();sector(0.0,3.8,z-0.131,4.51,0.83,0.94,a,a+0.022);}
        i+=1;
    }
}
fn forgeWheel(x:f64,y:f64,z:f64,size:f64,phase:f64){
    var i:i64=0;
    while i<32{
        let a=(i as f64)*0.19634954+phase;
        bronze();sector(x,y,z,1.31*size,0.26*size,0.17,a,a+0.194);
        steel();sector(x,y,z+0.07,1.54*size,0.21*size,0.16,a,a+0.102);
        gold();sector(x,y,z-0.02,1.39*size,0.043*size,0.03,a+0.025,a+0.17);
        if i%4==0{
            iron();sector(x,y,z+0.18,0.33*size,0.99*size,0.17,a,a+0.15);
            ember();sector(x,y,z+0.158,0.49*size,0.67*size,0.02,a+0.044,a+0.071);
        }
        i+=1;
    }
    steel();sleeve(x,y,z,0.22*size,0.446*size,0.25,24);
    gold();sleeve(x,y,z+0.04,0.001,0.21*size,0.04,24);
}
fn buttress(x:f64,z:f64){
    var i:i64=0;
    while i<13{
        let u=(i as f64)*0.43;
        let y=0.96+u;
        bronze();box(x,y,z,0.16,0.29,0.13);
        steel();box(x,y,z-0.093,0.12,0.16,0.08);
        if i%3==0{gold();box(x,y,z-0.144,0.041,0.043,0.017);}
        i+=1;
    }
}
fn chainLine(x:f64,z:f64,length:i64){
    var i:i64=0;
    while i<length {
        let y=7.6-0.235*(i as f64);
        let twist=(i as f64)*1.61+z*0.19;
        bronze();if i%3==0{steel();}
        forgedLoop(x,y,z,twist,0.077,0.153,0.022,12,6);
        i+=1;
    }
    let y=7.6-0.235*(length as f64);
    iron();revolve(x,y-0.075,z,0.34,0.088,0.179,16);revolve(x,y-0.75,z,0.173,0.336,0.154,16);
    gold();revolve(x,y-0.61,z,0.207,0.207,0.54,16);
    var s:f64= -1.0;while s<=1.0{
        bronze();box(x+0.17*s,y-0.35,z-0.195,0.064,0.61,0.064);box(x+0.17*s,y-0.35,z+0.195,0.064,0.61,0.064);s+=2.0;
    }
}
fn sanctuary(){
    vault(4.68);vault(-5.34);vault(10.03);
    var side:f64= -1.0;
    while side<=1.0{
        var i:i64=0;
        while i<5{
            let z= -10.0+5.0*(i as f64);
            buttress(side*4.77,z-0.78);buttress(side*6.13,z-0.78);
            bronze();box(side*5.45,3.62,z-0.69,1.23,5.84,0.19);
            iron();box(side*5.45,3.61,z-0.813,0.92,5.49,0.18);
            ember();box(side*5.45,3.61,z-0.924,0.32,4.97,0.068);
            gold();box(side*5.45,3.61,z-0.966,0.069,4.84,0.029);
            if i%2==0 {solid(side*5.45,3.62,z-0.76,1.56,6.14,0.46);}
            i+=1;
        }
        chainLine(side*3.93,2.4,16);chainLine(side*2.74,7.15,11);
        chainLine(side*3.86,-7.77,14);
        i=0;
        while i<13{
            let z= -12.0+2.0*(i as f64);
            if absf(z)==8.0 || absf(z)==10.0 || absf(z)==6.0 {i+=1;continue;}
            var j:i64=0;
            while j<4{
                let y=1.42+1.26*(j as f64);
                steel();box(side*7.07,y,z,0.18,1.17,1.91);
                iron();box(side*6.951,y,z,0.107,0.90,1.62);
                bronze();box(side*6.89,y+0.027,z,0.055,0.071,1.21);
                j+=1;
            }
            if absf(z)>2.0 {solid(side*7.05,3.3,z,0.34,5.0,2.0);}
            bronze();box(side*6.87,3.29,z-0.99,0.19,5.64,0.12);
            i+=1;
        }
        solid(side*7.05,3.6,0.0,0.34,5.56,5.0);
        i=0;
        while i<19{
            let z= -11.88+(i as f64)*1.32;
            steel();box(side*2.315,0.019,z,0.362,0.06,1.268);
            iron();box(side*2.315,0.059,z,0.24,0.036,1.15);
            bronze();box(side*2.315,0.084,z,0.177,0.02,0.046);
            i+=1;
        }
        side+=2.0;
    }
}
