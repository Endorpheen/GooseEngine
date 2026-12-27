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
        iron();box(x,3.8,z+side*0.81,0.61,5.9,0.14);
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
    surfaceMode=10.0;density=1.0;
    point(-1.0,-1.0,0.0,0.0,0.0,1.0);point(3.0,-1.0,0.0,2.0,0.0,1.0);point(-1.0,3.0,0.0,0.0,2.0,1.0);
    surfaceMode=0.0;density=18.0;
    iron();
    solidBox(0.0,-0.73,0.0,24.0,0.5,26.0);
    solidBox(0.0,8.2,0.0,24.0,0.4,26.0);
    var side:f64=-1.0;
    while side<=1.0 {
        iron();
        solidBox(side*12.0,4.0,0.0,0.5,8.0,26.0);
        solidBox(0.0,4.0,side*13.0,24.0,8.0,0.5);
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
        while k<12{
            let y=0.34+(k as f64)*0.67;
            var t:i64=-10;
            while t<10 {
                let x=(t as f64)*1.39+0.67*((k%2) as f64);
                stone(x,y,side*12.5);box(x,y,side*12.62,1.36,0.64,0.28);
                stone(side*11.5,y,x);box(side*11.62,y,x,0.28,0.64,1.36);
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
        iron();box(0.0,7.75,z,23.5,0.49,0.72);
        steel();box(0.0,7.46,z,23.5,0.14,0.87);
        ember();box(0.0,7.37,z,5.5,0.06,0.12);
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
    hearth();flushMesh();staticCount=countV;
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
