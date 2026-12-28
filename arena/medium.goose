// Consume the completed audio block before the next worker submission.
fn readMouth(dt:f64){
    if speaker<0{return;}
    var peak:f64=0.0;var i:i64=0;
    let frames=voiceFrame-voiceBlockStart;
    while i<frames && i<8192{peak=maxf(peak,absf(narration[..][i]));i+=5;}
    jawLevel+=(minf(1.0,peak*2.7)-jawLevel)*minf(1.0,dt*22.0);
}
fn vestment(q:i64){
    if q==0{material(0.19,0.64,0.67,0.13);}
    if q==1{material(0.53,0.09,0.05,0.11);}
    if q==2{material(0.39,0.079,0.41,0.08);}
    if q==3{material(0.78,0.72,0.57,0.12);}
    if q==4{material(0.59,0.24,0.06,0.25);}
    if q==5{material(0.19,0.16,0.13,0.22);}
    if q==6{material(0.16,0.32,0.55,0.25);}
}
fn mediumBody(q:i64,t:f64){
    let u=t*1.9+(q as f64);
    var lip:f64=0.0;var gesture:f64=0.0;
    if speaker==q{lip=jawLevel;gesture=0.74+0.24*sin(2.4*u);}
    poseJoint(1,0,joint(0.0,0.9,0.0),joint(0.0,0.047*sin(u),0.0),0.062*sin(u),0.09*cos(u),0.04*sin(u),1.0,1.0);
    bendJoint(2,1,joint(0.0,1.48,0.0),0.12*lip,0.14*cos(1.23*u),0.12*sin(0.6*u));
    bendJoint(3,2,joint(0.0,1.64,0.0),-0.44*lip,0.0,0.0);
    bindRigid(1);vestment(q);oval(0.0,0.86,0.0,0.34,0.87,0.24,0.0,-0.36,16);
    gilded();oval(0.0,1.42,0.0,0.43,0.103,0.29,0.0,0.0,16);
    bindRigid(2);material(0.21,0.15,0.12,0.19);oval(0.0,1.71,0.0,0.228,0.29,0.217,0.0,-0.17,16);
    material(0.81,0.68,0.48,0.22);oval(0.0,1.785,-0.109,0.236,0.219,0.161,0.0,-0.1,16);
    bindRigid(3);bronze();oval(0.0,1.591,-0.144,0.144,0.072,0.104,0.0,0.0,12);
    var s:f64= -1.0;while s<=1.0{
        bindRigid(2);iron();oval(s*0.097,1.767,-0.245,0.079,0.061,0.036,0.0,0.0,12);
        let blink=clamp(23.0*(1.0-sin(u*1.35)),0.04,1.0);
        material(3.2,1.13,0.17,0.0);oval(s*0.096,1.767,-0.277,0.038,0.031*blink,0.016,0.0,0.0,10);
        gilded();tube(0.027*s,1.82+0.02*lip,-0.273,0.19*s,1.874,-0.212,0.013,7);
        vestment(q);
        if q==3{oval(s*0.155,2.18,0.0,0.082,0.383,0.058,0.13*sin(u+s),0.1,14);}
        if q==0{oval(s*0.238,1.758,0.0,0.063,0.168,0.151,0.0,0.0,12);}
        if q==1{
            var b:i64=0;while b<5{
                let a=(b as f64)*0.34;tube(s*0.12,1.83,0.0,s*(0.21+0.19*sin(a)),1.79+0.46*cos(a),0.16,0.032,7);b+=1;
            }
        }
        if q==4{
            gilded();var tooth:i64=0;while tooth<4{
                let a=0.028+0.059*(tooth as f64);
                tube(a*s,1.91,0.0,a*s*1.51,2.38-a,0.0,0.029,9);tooth+=1;
            }
        }
        if q==5{
            iron();tube(s*0.153,1.77,-0.139,s*0.35,1.54,-0.179,0.082,10);
            bronze();oval(s*0.35,1.54,-0.179,0.096,0.096,0.097,0.0,0.0,10);
        }
        if q==6{material(0.18,0.98,1.9,0.15);tube(s*0.16,1.72,-0.19,s*0.22,1.37,-0.23,0.021,7);}
        if q==2{
            let h=2.1+0.06*(q as f64);
            tube(s*0.11,1.93,0.0,s*0.31,h,0.0,0.073,10);
            gilded();oval(s*0.31,h,0.0,0.091,0.091,0.091,0.0,0.0,10);
        }
        let arm=4+2*ifSide(s);
        bendJoint(arm,1,joint(0.31*s,1.37,0.0),0.19+gesture*0.54,0.0,s*(0.28+0.19*sin(u+s)));
        bendJoint(arm+1,arm,joint(0.34*s,0.99,0.0),0.79+gesture+0.21*cos(u+s),0.0,0.0);
        bindRigid(arm);vestment(q);tube(s*0.31,1.38,0.0,s*0.34,0.99,0.0,0.104,12);
        bindRigid(arm+1);tube(s*0.34,0.99,0.0,s*0.34,0.68,0.0,0.081,12);
        gilded();oval(s*0.34,0.63,0.0,0.066,0.092,0.048,0.0,0.0,10);
        var finger:i64=0;while finger<4{
            let a=(finger as f64)-1.5;
            tube(s*0.34+a*0.024,0.6,0.0,s*0.34+a*0.039,0.459+0.019*absf(a),-0.046,0.012,6);finger+=1;
        }
        s+=2.0;
    }
}
fn sealMesh(k:i64,t:f64){
    let y=1.42+0.08*sin(t*2.7);
    bronze();tube(0.0,0.0,0.0,0.0,0.93,0.0,0.049,10);
    if k==4{
        material(3.5,1.07,0.12,0.0);oval(0.0,y,0.0,0.18,0.18,0.067,0.0,0.0,14);
        var j:i64=0;while j<12{
            let a=(j as f64)*0.523599+t;
            tube(0.22*cos(a),y+0.22*sin(a),0.0,0.33*cos(a),y+0.33*sin(a),0.0,0.018,6);j+=1;
        }
    }else{
        material(0.25,1.89,3.8,0.0);var i:i64=0;while i<20{
            let a=(i as f64)*0.204-2.04;let b=a+0.204;
            tube(-0.25*cos(a),y+0.25*sin(a),0.0,-0.25*cos(b),y+0.25*sin(b),0.0,0.061*cos(a*0.73),8);i+=1;
        }
    }
}
fn drawOracles(t:f64){
    if !exploring() && !arrivalReady{return;}
    let old=surfaceMode;surfaceMode=0.0;portalCPU=true;
    var q:i64=0;while q<7{
        var k:i64=0;while k<=5{
            let p=oracleSpot(q,k);let dx=eyeX-p.x;let dz=eyeZ-p.z;
            let d=sqrt(dx*dx+dz*dz);
            if d<19.0{
                worldRoot(p.x,p.y,p.z,-dz/maxf(0.001,d),dx/maxf(0.001,d));bindRigid(0);
                if k==0{mediumBody(q,t);}else{sealMesh(k,t);}
            }
            if questStages[..][q]!=1{break;}if k==0{k=4;}else{k+=1;}
        }
        q+=1;
    }
    bindRigid(0);portalCPU=false;surfaceMode=old;
}
