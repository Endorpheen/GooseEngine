// Treat lightning and thunder as two arrivals from one world-space source.
var boltX:f64=0.0;var boltZ:f64=0.0;var boltY:f64=0.0;
var lightning:f64=0.0;var flashes:i64=0;var lastStrike:i64= -1;
var soundDue:f64= -1.0;var strikeAge:f64=0.0;
fn soundDelay(distance:f64,celsius:f64)->f64{
    return distance/clamp(331.3+0.606*celsius,280.0,395.0);
}
fn stormTick(t:f64){
    lightning=0.0;
    if rainRate<0.61 || eyeZ<60.0 || film!=0{soundDue= -1.0;return;}
    let cycle=floor(t/5.67) as i64;strikeAge=t-(cycle as f64)*5.67;
    if cycle!=lastStrike{
        let a=yaw+0.38*sin((cycle as f64)*2.399963);let radius=36.0+noise(t,8.0)*23.0;
        boltX=eyeX+radius*sin(a);boltZ=maxf(65.0,eyeZ+radius*cos(a));boltY=groundHeight(boltX,boltZ);
        let x=boltX-eyeX;let z=boltZ-eyeZ;let y=boltY-eyeY;
        soundDue=t+soundDelay(sqrt(x*x+y*y+z*z),temperature);
        lastStrike=cycle;flashes+=1;
    }
    if soundDue>=0.0 && t>=soundDue{
        soundAt(33,boltX,boltY,boltZ,46.0);soundDue= -1.0;
    }
    if settings[25]==0{
        let u=sat01(strikeAge/1.53);
        lightning=0.247*sin(u*3.141592654)*sin(u*3.141592654);
    }else{
        lightning=sat01(1.0-strikeAge*2.7)*(0.56+0.44*cos(51.0*strikeAge));
    }
}
fn lightningMesh(){
    if lightning<0.002{return;}
    let seed=lastStrike as f64;let gain=lightning*13.0;
    var x=boltX;var y=boltY;var z=boltZ;var i:i64=0;
    while i<32{
        let f=i as f64;let h=1.28+0.48*noise(f,seed);
        let a=x+1.86*(noise(f,seed+0.41)-0.48);let b=z+1.93*(noise(f,seed+1.21)-0.48);
        material(1.49+gain*0.67,1.63+gain*0.91,1.87+gain,0.02);
        tube(x,y,z,a,y+h,b,0.041+0.054*lightning,5);
        if i%5==1{
            var k:i64=0;var p=joint(a,y+h,b);
            while k<5{
                let u=k as f64;let q=joint(p.x+2.6*(noise(u,f)-0.33),p.y-0.88,p.z+2.3*(noise(f,u)-0.5));
                tube(p.x,p.y,p.z,q.x,q.y,q.z,0.032-0.005*u,4);p=q;k+=1;
            }
        }
        x=a;y+=h;z=b;i+=1;
    }
}
// Each falling streak has a tapered transmission profile in the volume pass.
fn downpour(t:f64){
    if rainRate<0.01{return;}
    let c=cos(yaw);let s=sin(yaw);let u=sin(pitch);let v=cos(pitch);
    surfaceMode=5.6;density=1.0;
    let count=(rainRate*4600.0) as i64;var i:i64=0;
    while i<count{
        let f=i as f64;let seed=noise(f,3.83);
        let x=wrapCell(36.0*noise(f,6.31)-eyeX+t*2.2+sin(t*1.72+seed),17.0);
        let z=wrapCell(36.0*noise(f,4.14)-eyeZ+t*0.347,17.0);
        let y=wrapCell(21.0*noise(f,1.26)-eyeY-t*(10.31+seed*3.89),10.0);
        let h=x*s+z*c;let d=h*v+y*u;
        if d>0.68 && d<16.0 && absf(c*x-s*z)<1.33*d && absf(y*v-h*u)<0.72*d && y+eyeY>groundHeight(x+eyeX,z+eyeZ){
            let r=0.006+0.008*seed;let w=0.076+0.096*seed;
            let a=eyeX+x;let b=eyeY+y;let e=eyeZ+z;let k=0.034*breeze;
            material(0.447,0.614,0.779,0.43*sat01(0.31*(16.0-d)));
            point(a-r*c,b,e+r*s,-1.0,-1.0,1.0);point(a+r*c,b,e-r*s,1.0,-1.0,1.0);point(a-r*c-k,b+w,e+r*s,-1.0,1.0,1.0);
            point(a-r*c-k,b+w,e+r*s,-1.0,1.0,1.0);point(a+r*c,b,e-r*s,1.0,-1.0,1.0);point(a+r*c-k,b+w,e-r*s,1.0,1.0,1.0);
        }
        i+=1;
    }
    surfaceMode=0.0;density=18.0;
}
