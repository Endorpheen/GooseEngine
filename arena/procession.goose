fn reptile(fine:bool){
    bindRigid(1);scaleHide();
    if fine{
        oval(0.0,1.259,0.0,0.306,0.441,0.186,0.0,-0.31,13);
        oval(0.0,1.62,-0.047,0.162,0.29,0.166,0.0,0.04,9);
        var p:f64= -1.0;while p<=1.0{
            oval(p*0.127,1.432,-0.113,0.148,0.121,0.087,p*0.054,0.05,9);
            var plate:i64=0;while plate<4{let y=1.069+(plate as f64)*0.071;material(0.48,0.47,0.285,-0.97);oval(p*0.063,y,-0.16,0.072,0.047,0.039,p*0.009,0.0,7);plate+=1;}
            scaleHide();p+=2.0;
        }
    }else{
        revolve(0.0,0.85,0.0,0.19,0.29,0.68,8);revolve(0.0,1.53,0.0,0.29,0.149,0.24,8);
    }
    bindRigid(2);var n:i64=7;if fine{n=14;}
    if fine{skullLoft();}else{
        oval(0.0,1.86,-0.121,0.22,0.191,0.26,0.0,0.16,n);
        oval(0.0,1.806,-0.358,0.147,0.091,0.235,0.0,0.11,n);
    }
    if fine{
        material(0.158,0.042,0.036,0.114);bindPair(2,3,6);
        oval(0.0,1.764,-0.338,0.137,0.067,0.208,0.0,0.0,9);
    }
    bindRigid(3);material(0.51,0.468,0.278,-0.97);
    oval(0.0,1.728,-0.324,0.149,0.064,0.242,0.0,-0.1,7);
    bindRigid(1);material(0.82,0.054,0.029,0.16);
    revolve(0.0,1.57,0.0,0.283,0.216,0.099,8);
    material(0.094,0.106,0.079,0.24);revolve(0.0,0.78,0.0,0.231,0.201,0.24,8);
    var s:f64= -1.0;while s<=1.0{
        let side=wingRoot(s)-13;
        bindRigid(2);material(1.18,0.721,0.196,0.23);
        if fine{
            bindRigid(13+side);
            oval(0.143*s,1.913,-0.317,0.048,0.041,0.049,s*0.01,0.06,9);
            iron();oval(0.148*s,1.913,-0.361,0.008,0.034,0.009,0.003*s,0.0,6);
            bindRigid(2);oval(0.084*s,1.859,-0.533,0.014,0.009,0.017,0.0,0.0,6);
            scaleHide();oval(0.14*s,1.954,-0.293,0.089,0.022,0.072,0.037*s,0.13,8);
            bindRigid(13+side);material(1.48,1.512,1.44,0.01);oval(0.154*s,1.927,-0.369,0.0045,0.004,0.0045,0.0,0.0,6);
            bindRigid(2);material(0.69,0.624,0.39,0.099);var tooth:i64=0;while tooth<7{
                let a= -0.289-0.036*(tooth as f64);let x=s*(0.14-0.002*(tooth as f64));
                meshTriangle(x,1.78,a,x,1.734,a-0.014,x,1.78,a-0.026);tooth+=1;
            }
            scaleHide();
            var j:i64=0;while j<6{
                let u=(j as f64)*0.064;
                meshTriangle(0.15*s,2.01,-0.159+u,0.18*s,2.18-u*0.26,-0.052+u,0.15*s,2.005,-0.095+u);j+=1;
            }
        }else{box(0.15*s,1.919,-0.304,0.053,0.04,0.06);}
        scaleHide();bindRigid(4+side);
        let shoulder=joint(0.234*s,1.49,0.0);let elbow=joint(0.351*s,1.139,-0.028);let wrist=joint(0.353*s,0.819,-0.105);
        if fine{
            oval(s*0.238,1.487,0.0,0.138,0.135,0.154,0.026*s,0.08,10);
            muscle(shoulder,elbow,0.092,0.069,0.052);
        }else{tube(s*0.234,1.49,0.0,s*0.351,1.139,-0.028,0.085,n);}
        bindRigid(6+side);
        if fine{muscle(elbow,wrist,0.081,0.052,0.031);}
        else{tube(s*0.351,1.139,-0.028,s*0.353,0.819,-0.105,0.073,n);}
        if fine{
            oval(0.35*s,1.139,-0.028,0.083,0.093,0.084,0.0,0.0,6);
            clenchedHand(s);
        }else{box(0.353*s,0.778,-0.11,0.143,0.18,0.137);}
        material(0.113,0.137,0.104,0.29);
        let hip=joint(0.127*s,0.92,0.0);let knee=joint(0.129*s,0.482,-0.059);let ankle=joint(0.13*s,0.083,0.0);
        bindRigid(8+side);
        if fine{muscle(hip,knee,0.116,0.082,0.046);}else{tube(hip.x,hip.y,hip.z,knee.x,knee.y,knee.z,0.107,n);}
        bindRigid(10+side);
        if fine{muscle(knee,ankle,0.084,0.061,0.027);oval(knee.x,knee.y,knee.z,0.091,0.098,0.091,0.0,0.0,7);}
        else{tube(knee.x,knee.y,knee.z,ankle.x,ankle.y,ankle.z,0.088,n);}
        bindRigid(15+side);if fine{oval(0.13*s,0.09,-0.061,0.111,0.087,0.192,0.0,0.0,7);}
        else{box(0.13*s,0.082,-0.064,0.187,0.164,0.32);}
        s+=2.0;
    }
    bindPair(1,12,5);scaleHide();tube(0.0,0.968,0.0,0.0,0.453,0.827,0.079,7);
    tube(0.0,0.453,0.827,0.0,0.33,1.295,0.047,7);
}
// Each strip is anchored between two columns of the cloth skeleton.
fn clothPoint(x:f64,y:f64,z:f64){
    let u=clamp(x/0.18,0.0,9.9999);let i=u as i64;bindPair(1+i,2+i,1);
    point(x,y,z,x,u-(i as f64),1.0);
}
fn clothQuad(x:f64,y:f64,a:f64,b:f64,c:f64,d:f64,z:f64){
    clothPoint(x,y,z);clothPoint(x+a,y+b,z);clothPoint(x+c,y+d,z);
    clothPoint(x+c,y+d,z);clothPoint(x+a,y+b,z);clothPoint(x+a+c,y+b+d,z);
}
fn redBanner(){
    bindRigid(0);material(0.52,0.287,0.087,0.32);tube(0.0,-0.4,0.0,0.0,2.27,0.0,0.026,7);
    material(1.7,1.1,0.18,0.06);oval(0.0,2.29,0.0,0.052,0.085,0.052,0.0,0.05,6);
    material(1.26,0.035,0.021,0.105);surfaceMode=0.34;
    var j:i64=0;while j<10{
        var k:i64=0;while k<6{
            clothQuad(0.18*(j as f64),1.13+0.18*(k as f64),0.18,0.0,0.0,0.18,0.0);k+=1;
        }
        j+=1;
    }
    surfaceMode=0.0;material(1.79,1.226,0.054,0.01);
    var faceSign:f64= -1.0;while faceSign<=1.0{
        let z=faceSign*0.015;
        j=0;while j<16{
            let a=1.08-0.218*(j as f64);let b=a-0.218;
            let r=0.307;let w=0.012+0.062*sin((j as f64)*0.19635);
            let u=0.891+r*cos(a);let v=1.676+r*sin(a);
            clothQuad(u,v,r*(cos(b)-cos(a)),r*(sin(b)-sin(a)),-w*cos(a),-w*sin(a),z);j+=1;
        }
        clothQuad(0.64,1.336,0.16,0.191,0.046,-0.036,z);
        clothQuad(0.717,1.867,0.411,-0.489,0.061,0.054,z);
        clothQuad(0.618,1.767,0.244,0.218,0.079,-0.079,z);
        faceSign+=2.0;
    }
}
fn bakeMarchers(){
    beginRest(2);reptile(true);endRest(2);beginRest(3);reptile(false);endRest(3);
    beginRest(6);redBanner();endRest(6);
}
var clothZ:f64[220];var clothSpeed:f64[220];var clothClock:f64=0.0;
fn fabricTick(t:f64){
    let dt=clamp(t-clothClock,0.0,0.05);clothClock=t;
    var j:i64=0;while j<3{
        var k:i64=0;while k<20{
            let start=k*11;var i:i64=1;while i<=10{
                let u=start+i;let here=clothZ[..][u];var next=here;if i<10{next=clothZ[..][u+1];}
                let lap=clothZ[..][u-1]+next-2.0*here;
                let wind=sin(t*5.7-(i as f64)*0.86+(k as f64)*0.73);
                let force=117.0*lap+15.2*wind-5.8*clothSpeed[..][u]-12.0*here;
                clothSpeed[u]=clothSpeed[..][u]+dt*force/3.0;i+=1;
            }
            i=1;while i<=10{let u=start+i;clothZ[u]=clothZ[..][u]+clothSpeed[..][u]*dt/3.0;i+=1;}k+=1;
        }
        j+=1;
    }
}
fn marchPose(x:f64,z:f64,t:f64,k:i64,flag:i64,heading:f64){
    let seed=k as f64;let gait=t*6.283185307+0.36*sin(seed);
    let wave=sin(gait);let chant=sat01(0.5+1.09*sin(t*3.141592654-0.14+0.24*cos(seed)));
    let salute=chant*chant*(3.0-2.0*chant);
    let tilt=heading+0.047*sin(t+seed);worldRoot(x,0.025,z,cos(tilt),sin(tilt));
    poseJoint(1,0,joint(0.0,0.94,0.0),joint(wave*0.046,absf(wave)*0.039,0.0),0.056,0.116*wave,-0.033*wave,1.0,1.0);
    bendJoint(2,1,joint(0.0,1.621,-0.076),0.06*sin(gait+0.53),0.174*sin(t*1.41+seed),0.023*wave);
    bendJoint(3,2,joint(0.0,1.803,-0.138),-0.33*salute*absf(sin(t*12.3)),0.0,0.0);
    let blink=1.0-0.906*sat01((cos(t*1.6+seed*3.49)-0.994)*173.0);
    var eye:i64=0;while eye<2{
        let ex=((eye as f64)*2.0-1.0)*0.143;
        poseJoint(13+eye,2,joint(ex,1.913,-0.317),joint(0.006*sin(t*4.9+seed),0.0,0.0),0.0,0.0,0.0,1.0,blink);eye+=1;
    }
    bendJoint(12,1,joint(0.0,0.96,0.09),0.11*wave,0.45*sin(gait-1.6),0.0);
    var s:f64= -1.0;while s<=1.0{
        let i=wingRoot(s)-13;let hip=joint(0.127*s,0.915,0.0);
        let step=gait+(s+1.0)*1.570796327;let liftFoot=maxf(0.0,sin(step));
        let target=joint(hip.x,0.068+0.107*liftFoot,0.207*cos(step));
        let leg=solveLimb(hip,target,joint(0.0,0.0,-1.0),0.442,0.403);
        let upper=vectorTo(hip,leg.hinge);let lower=vectorTo(leg.hinge,leg.tip);
        let thigh=atan2(-upper.z,-upper.y)-0.134;let shin=atan2(-lower.z,-lower.y)+0.147;
        bendJoint(8+i,0,hip,thigh,0.0,0.0);
        bendJoint(10+i,8+i,joint(0.129*s,0.482,-0.059),shin-thigh,0.0,0.0);
        bendJoint(15+i,10+i,joint(0.13*s,0.083,0.0),-shin+0.179*liftFoot,0.0,0.0);
        var lift=0.0;if s<0.0{lift=(2.51+0.261*sin(seed*3.13))*salute;}else if flag>=0{lift=0.71+0.12*wave;}
        bendJoint(4+i,1,joint(0.234*s,1.49,0.0),lift-0.31*s*wave,0.0,s*0.093);
        bendJoint(6+i,4+i,joint(0.351*s,1.139,-0.028),0.47+0.46*salute+0.088*sin(seed),0.0,0.0);s+=2.0;
    }
    let dx=eyeX-x;let dz=eyeZ-z;
    if dx*dx+dz*dz<49.0{queueSkin(2,17,0.0);}else{queueSkin(3,17,0.0);}
    if flag<0{return;}
    let hand=transformed(transforms[..][7],joint(0.353,0.774,-0.11));
    let yawFlag=heading+0.21*sin(t*2.65+seed);worldRoot(hand.x,hand.y,hand.z,cos(yawFlag),sin(yawFlag));
    var i:i64=0;while i<11{
        let f=(i as f64)*0.1;let dzCloth=clothZ[..][flag*11+i];
        poseJoint(1+i,0,joint(f*1.8,1.69,0.0),joint(-0.034*f,-0.143*f*f+0.056*f*wave,dzCloth),dzCloth*0.37,0.0,0.0,1.0,1.0);i+=1;
    }
    queueSkin(6,12,0.0);
}
var marching:i64=0;
fn procession(t:f64){
    fabricTick(t);var i:i64=0;marching=0;var f:i64=0;
    while i<96{
        let lane=i%4;let row=i/4;let radius=1.34+2.32*(lane as f64);
        let arc=3.141592654*radius;let length=42.0+2.0*arc;
        let phase=(row as f64)*length/24.0+0.86*t+0.63*(lane as f64);let u=phase-length*floor(phase/length);
        var x=64.0-radius;var z=50.5-u;var heading:f64=0.0;
        if u>21.0 && u<=21.0+arc{heading=(u-21.0)/radius;x=64.0-radius*cos(heading);z=29.5-radius*sin(heading);}
        else if u>21.0+arc && u<=42.0+arc{x=64.0+radius;z=29.5+u-21.0-arc;heading=3.141592654;}
        else if u>42.0+arc{heading=3.141592654+(u-42.0-arc)/radius;x=64.0-radius*cos(heading);z=50.5-radius*sin(heading);}
        var flag:i64= -1;if i%5==1{flag=f;f+=1;}
        marchPose(x,z,t,i,flag,heading);i+=1;marching+=1;
    }
}
fn scaleHide(){material(0.39,0.462,0.231,-0.97);}
// Cross-sections along the skull, from the occiput to the tip of the muzzle.
fn muzzleProfile(t:f64)->Joint{
    let orbit=hollow((t-0.58)*5.6,0.0);let tip=hollow((t-0.898)*10.0,0.0);
    let taper=sqrt(maxf(0.0,1.0-(2.0*t-1.0)*(2.0*t-1.0)));
    let w=(0.241-0.105*t+0.041*orbit+0.108*tip)*taper;
    let h=(0.249-0.176*t+0.041*tip-0.057*orbit)*taper;
    return joint(w,h,1.877-0.083*t+0.027*tip);
}
fn snoutPoint(t:f64,a:f64){
    let u=muzzleProfile(t);let s=sin(a);let c=cos(a);
    let cheek=0.024*hollow((t-0.47)*6.0,(s+0.39)*2.7);
    let eye=0.043*hollow((t-0.61)*8.0,(s-0.51)*4.0);
    let ridge=0.038*hollow((t-0.55)*7.0,(s-0.82)*4.1);
    let p=muzzleProfile(t-0.008);let q=muzzleProfile(t+0.008);
    let slope=((q.x-p.x)*c*c+((q.y-p.y)*s+q.z-p.z)*s)/0.01168;
    curved((u.x+cheek-eye+ridge)*c,u.z+s*u.y+ridge*0.49,0.135-0.73*t,c,s*1.14,slope);
}
fn skullLoft(){
    scaleHide();var j:i64=0;while j<18{
        let t=(j as f64)/18.0;let v=t+1.0/18.0;
        var i:i64=0;while i<20{
            let a=0.314159265*(i as f64);let b=a+0.314159265;
            snoutPoint(t,a);snoutPoint(t,b);snoutPoint(v,a);
            snoutPoint(t,b);snoutPoint(v,a);snoutPoint(v,b);i+=1;
        }
        j+=1;
    }
}
// The middle section follows the muscle belly, tapering at each tendon.
fn muscle(a:Joint,b:Joint,r:f64,q:f64,bulk:f64){
    let axis=unitJoint(vectorTo(a,b));let u=bendPlane(axis,joint(1.0,0.0,0.0));
    let v=jcross(axis,u);
    var first=SkinRing{center:a,axis:axis,u:u,v:v,r:r,slope: -0.32};
    var i:i64=1;while i<=5{
        let t=(i as f64)*0.2;let d=sin(t*3.141592654);
        let point=offsetJoint(a,vectorTo(a,b),t);
        let next=SkinRing{center:point,axis:axis,u:u,v:v,r:r+(q-r)*t+bulk*d*d,slope:(r-q-bulk*3.141592654*sin(6.283185307*t))/maxf(jlength(vectorTo(a,b)),0.01)};
        skinBand(data[..0],-1,first,next,9);first=next;i+=1;
    }
}
fn clenchedHand(s:f64){
    // Thenar pad, four metacarpals and three folded phalanges per digit.
    let x=s*0.352;
    scaleHide();oval(x,0.788,-0.109,0.076,0.087,0.067,0.0,0.06,9);
    var i:i64=0;while i<4{
        let f=(i as f64)-1.5;let u=x+s*f*0.034;
        let y=0.729+0.006*f*f;let z= -0.116+0.005*f*f;
        let r=0.020-0.0016*absf(f);
        material(0.451,0.493,0.24,-0.97);
        oval(u,y,z,r,0.029,r*1.16,0.0,0.09,6);
        tube(u,y+0.009,z,u,y-0.014,z-0.047,r,7);
        oval(u,y-0.013,z-0.048,r,0.024,r,0.0,0.0,6);
        scaleHide();tube(u,y-0.013,z-0.048,u-s*0.006,y+0.024,z-0.075,r*0.95,7);
        tube(u-s*0.006,y+0.024,z-0.075,u-s*0.009,y+0.057,z-0.062,r*0.81,6);
        i+=1;
    }
    tube(x-0.056*s,0.821,-0.119,x-0.068*s,0.78,-0.171,0.029,9);
    tube(x-0.068*s,0.78,-0.171,x-0.011*s,0.765,-0.204,0.024,9);
    material(0.324,0.274,0.138,0.282);
    oval(x-0.012*s,0.766,-0.225,0.018,0.013,0.007,0.002*s,0.0,7);
}
