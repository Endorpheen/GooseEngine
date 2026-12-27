// A radial stage with gaps aligned to both entrances.
fn tentPoint(a:f64,r:f64,y:f64,l:f64){
    point(64.0+r*cos(a),y,-41.0+r*sin(a),a*r,y,l);
}
fn tentStrip(a:f64,b:f64,r:f64,y:f64,q:f64,h:f64){
    tentPoint(a,r,y,0.82);tentPoint(b,r,y,0.92);tentPoint(a,q,h,0.84);
    tentPoint(b,r,y,0.92);tentPoint(a,q,h,0.84);tentPoint(b,q,h,0.97);
}
fn bigTop(){
    ringArchitecture();
    material(0.137,0.085,0.067,0.253);solidBox(64.0,-0.41,-41.0,42.0,0.82,42.0);
    solid(43.1,6.0,-41.0,0.33,12.0,42.0);solid(64.0,6.0,-62.0,42.0,12.0,0.31);
    solidBox(83.5,4.0,-20.0,3.0,8.0,0.43);solidBox(44.5,4.0,-20.0,3.0,8.0,0.43);
    solidBox(85.0,5.1,-48.5,0.33,10.2,27.0);solidBox(85.0,5.1,-25.5,0.33,10.2,11.0);
    solidBox(87.9,-0.31,-27.5,5.8,0.62,15.0);
    solidBox(90.8,3.0,-27.5,0.36,6.0,15.0);solidBox(87.9,3.0,-35.0,6.1,6.0,0.31);
    solidBox(87.9,6.05,-27.5,5.8,0.22,15.0);
    var i:i64=0;while i<96{
        let a=0.065449847*(i as f64);let b=a+0.065449847;
        let x=cos(a);let z=sin(a);
        let gate=(z>0.0 && absf(x)<0.196) || (x>0.0 && z>0.23 && z<0.585);
        if i%4<2{textile(0.478,0.059,0.062);}else{textile(0.148,0.126,0.119);}
        let r=19.68;
        if !gate{tentStrip(a,b,r,0.0,r,9.0);solid(64.0+19.81*x,4.0,-41.0+19.81*z,1.3,8.0,1.3);}
        tentStrip(a,b,r,9.0,10.0,12.51);tentStrip(a,b,10.0,12.51,2.0,18.3);
        standardSurface();
        if i%6==0 && !gate{
            bronze();tube(64.0+19.32*x,0.0,-41.0+19.32*z,64.0+19.32*x,9.15,-41.0+19.32*z,0.119,8);
            tube(64.0+19.32*x,9.15,-41.0+19.32*z,64.0+2.0*x,18.4,-41.0+2.0*z,0.074,7);
        }
        if !gate{
            var j:i64=0;while j<3{
                let u=11.2+2.11*(j as f64);let h=0.47+0.83*(j as f64);
                material(0.218,0.084,0.047,0.139);tentStrip(a,b,u,0.0,u,h);
                tentStrip(a,b,u,h,u+2.14,h);
                if j==0{solid(64.0+x*u,h*0.5,-41.0+z*u,0.93,h,0.93);}
                j+=1;
            }
        }
        material(0.185,0.126,0.121,0.364);tentStrip(a,b,6.39,0.0,6.39,0.206);
        material(0.316,0.178,0.142,0.319);tentStrip(a,b,6.39,0.206,0.0,0.206);
        bronze();tentStrip(a,b,6.34,0.211,6.12,0.211);
        if i%2==0{material(2.59,0.782,0.122,0.031);oval(64.0+6.368*x,0.139,-41.0+6.368*z,0.063,0.057,0.063,0.0,0.0,6);}
        material(1.72,0.48,0.095,0.054);tentStrip(a,b,18.6,7.44,18.6,7.51);
        tentStrip(a,b,4.67,14.61,4.67,14.74);i+=1;
    }
    i=0;while i<24{
        let z= -6.325+(i as f64)*0.55;
        let w=sqrt(maxf(0.0,6.36*6.36-z*z));
        solid(64.0,0.103,-41.0+z,2.0*w,0.206,0.55);i+=1;
    }
    stencil("THE LAST APPLAUSE",64.0,10.51,-20.61,0.0,-1.0,0.078,2);
}
fn ritualBody(seated:bool){
    bindRigid(1);material(0.153,0.092,0.117,0.17);
    var n:i64=15;if seated{n=7;}
    oval(0.0,1.21,0.0,0.256,0.521,0.189,0.041,-0.19,n);
    if !seated{
        var j:i64=0;while j<8{
            let y=1.09+(j as f64)*0.071;
            material(0.449,0.314,0.266,0.11);oval(0.0,y,-0.064,0.248-absf(y-1.42)*0.23,0.022,0.14,0.0,0.0,8);j+=1;
        }
    }
    bindPair(1,2,4);material(0.546,0.452,0.402,-0.64);tube(0.0,1.49,0.0,0.0,2.013,-0.186,0.074,9);
    bindRigid(2);material(0.817,0.754,0.618,0.142);oval(0.0,2.061,-0.176,0.169,0.269,0.164,0.01,-0.272,n);
    material(0.39,0.158,0.136,0.182);oval(0.0,1.888,-0.262,0.069,0.043,0.049,0.0,0.08,7);
    if !seated{
        material(0.314,0.108,0.092,0.141);var k:i64=0;while k<7{
            let p=(k as f64)*0.8976;let x=0.128*sin(p);let z= -0.17+0.129*cos(p);
            tube(x,2.16,z,x*1.52,2.41+0.123*sin(p*3.0),z+0.098,0.011,5);k+=1;
        }
    }
    material(0.056,0.013,0.02,0.29);oval(0.0,1.965,-0.309,0.026,0.079,0.041,0.0,0.1,7);
    var s:f64= -1.0;while s<=1.0{
        let j=wingRoot(s)-13;bindRigid(2);iron();
        oval(0.081*s,2.119,-0.315,0.046,0.073,0.03,s*0.012,0.0,7);
        if !seated{
            material(1.69,0.133,0.053,0.0);oval(0.079*s,2.108,-0.346,0.009,0.012,0.009,0.0,0.0,6);
            material(0.457,0.048,0.059,0.062);oval(0.082*s,2.01,-0.296,0.034,0.037,0.022,0.0,0.0,7);
        }
        material(0.273,0.073,0.087,0.23);bindRigid(4+j);
        let a=joint(s*0.192,1.55,0.0);let b=joint(s*0.49,1.065,-0.02);let c=joint(s*0.47,0.401,-0.16);
        if !seated{oval(a.x,a.y,a.z,0.105,0.115,0.112,0.0,0.18,7);}
        if seated{tube(a.x,a.y,a.z,b.x,b.y,b.z,0.056,6);}else{muscle(a,b,0.096,0.049,0.037);}
        bindRigid(6+j);material(0.54,0.47,0.436,-0.61);
        if !seated{oval(b.x,b.y,b.z,0.069,0.091,0.074,0.0,0.126,6);}
        if seated{tube(b.x,b.y,b.z,c.x,c.y,c.z,0.039,6);}
        else{
            muscle(b,c,0.058,0.042,0.025);oval(c.x,c.y,c.z,0.065,0.097,0.049,0.0,0.15,8);
            var f:i64= -2;while f<=2{
                let dx=(f as f64)*0.023;tube(c.x+dx,0.349,c.z,c.x+dx*2.15,0.136+absf(dx),c.z-0.048,0.011,5);f+=1;
            }
        }
        bindRigid(8+j);material(0.079,0.066,0.088,0.29);
        tube(0.137*s,0.959,0.0,s*0.174,0.499,-0.058,0.091,8);
        bindRigid(10+j);tube(s*0.174,0.499,-0.058,0.199*s,0.069,0.032,0.068,8);
        if !seated{oval(s*0.201,0.066,-0.074,0.088,0.061,0.184,0.0,0.0,8);}
        s+=2.0;
    }
}
fn bakePerformers(){
    beginRest(8);ritualBody(false);endRest(8);beginRest(9);ritualBody(true);endRest(9);
}
fn performer(x:f64,y:f64,z:f64,a:f64,t:f64,id:i64,seated:bool){
    let seed=id as f64;let wave=sin(t*2.71+seed*0.74);let beat=sin(t*3.4906585-0.7);
    var drop=sat01((-beat-0.4)*2.1);drop=drop*drop*(3.0-2.0*drop);
    var motion:f64=1.0;if seated{motion=0.0;drop=0.0;}
    worldRoot(x,y,z,cos(a),sin(a));
    let zero=joint(0.0,0.0,0.0);
    poseJoint(1,0,joint(0.0,0.94,0.0),joint(0.0,-0.57*drop,0.0),motion*(wave*0.48-1.21*drop),motion*1.21*sin(t*3.1+seed),motion*0.34*sin(t*2.1+seed),1.0+0.17*sin(seed),1.0+motion*wave*0.14);
    let watch=atan2(eyeX-x,z-eyeZ)-a;
    var angle=motion*1.29*sin(t*1.41+seed*3.72);
    if seated{angle=clamp(atan2(sin(watch),cos(watch)),-1.13,1.13)*sat01(0.5+sin(t*0.74+0.13*sin(seed))*0.66);}
    poseJoint(2,1,joint(0.0,1.657,-0.066),zero,-0.11+motion*0.45*cos(t*3.17),angle,0.28*sin(seed)+motion*wave*0.83,1.0,1.0);
    transforms[3]=transforms[..][2];
    var s:f64= -1.0;while s<=1.0{
        let j=wingRoot(s)-13;var lift=1.59+1.49*sin(t*2.93+s+seed*0.85);
        var kick=drop*1.13+0.16*wave*s;var elbow= -0.62+1.21*sin(t*2.72-s*0.93);
        if seated{lift=0.42;kick=1.38;elbow=0.984;}
        bendJoint(4+j,1,joint(0.192*s,1.55,0.0),lift,0.0,s*0.43*motion);
        bendJoint(6+j,4+j,joint(0.49*s,1.065,-0.02),elbow,0.0,-s*motion*0.84);
        poseJoint(8+j,0,joint(0.137*s,0.94,0.0),joint(0.0,-0.57*drop,0.0),kick,0.0,s*drop*0.41,1.0,1.0);
        bendJoint(10+j,8+j,joint(s*0.174,0.499,-0.058),-kick-0.94*drop,0.0,0.0);s+=2.0;
    }
    if seated{queueSkin(9,12,0.0);}else{queueSkin(8,12,0.0);}
}
fn ringWorld(t:f64){
    if eyeX<35.0 || eyeZ> -12.0 || !skinReady{fluidClock= -1.0;return;}
    let dt=clamp(t-fluidClock,0.0,0.042);fluidClock=t;
    let rhythm=showClock;
    var i:i64=0;while i<9{
        let a=(i as f64)*0.785398163;var r:f64=3.87;if i==8{r=0.0;}
        performer(64.0+r*cos(a),0.212,-41.0+r*sin(a),a-1.570796327,rhythm,i,false);i+=1;
    }
    i=0;while i<96{
        let a=(i as f64)*2.399963;let x=cos(a);let z=sin(a);
        if !(z>0.95 || (x>0.0 && z>0.21 && z<0.61)){
            let r=11.71+2.11*((i%3) as f64);
            performer(64.0+x*r,-0.42+0.83*((i%3) as f64),-41.0+z*r,a-1.570796327,rhythm,i,true);
        }
        i+=1;
    }
    fixtures();advanceFilm(dt,0.13);rainSamples(64.0,0.209,-41.0,t,dt,true);filmMesh(64.0,0.212,-41.0);
}
fn ringArchitecture(){
    var i:i64=0;while i<32{
        let a=(i as f64)*0.19634954;let b=a+0.19634954;
        let x=cos(a);let z=sin(a);let nx=cos(b);let nz=sin(b);
        bronze();tube(64.0+15.79*x,8.52,-41.0+15.79*z,64.0+15.79*nx,8.52,-41.0+15.79*nz,0.096,7);
        iron();tube(64.0+15.79*x,8.52,-41.0+15.79*z,64.0+5.96*x,14.18,-41.0+5.96*z,0.043,5);
        material(0.59,0.23,0.091,0.319);tube(64.0+6.01*x,13.71,-41.0+6.01*z,64.0+6.01*nx,13.71,-41.0+6.01*nz,0.109,8);
        var j:i64=0;while j<6{
            let u=(j as f64)/6.0;let v=u+1.0/6.0;
            let p=a+(b-a)*u;let q=a+(b-a)*v;
            let y=7.21-0.94*4.0*u*(1.0-u);let h=7.21-0.94*4.0*v*(1.0-v);
            textile(0.492,0.042,0.058);
            tentPoint(p,17.94,y,0.78);tentPoint(q,17.94,h,0.93);tentPoint(q,18.19,8.85,0.75);
            tentPoint(p,17.94,y,0.78);tentPoint(p,18.19,8.85,0.63);tentPoint(q,18.19,8.85,0.75);
            standardSurface();bronze();tube(64.0+17.94*cos(p),y,-41.0+17.94*sin(p),64.0+17.94*cos(q),h,-41.0+17.94*sin(q),0.046,5);
            if j%2==0{material(1.84,0.801,0.264,0.01);oval(64.0+17.94*cos(p),y-0.083,-41.0+17.94*sin(p),0.061,0.11,0.062,0.0,0.0,5);}
            j+=1;
        }
        if i%2==0 && !(z>0.94 && absf(x)<0.235){
            iron();tube(64.0+15.79*x,0.0,-41.0+15.79*z,64.0+15.79*x,8.52,-41.0+15.79*z,0.112,8);
            bronze();tube(64.0+15.79*x,7.37,-41.0+15.79*z,64.0+15.79*x,7.68,-41.0+15.79*z,0.198,8);
        }
        i+=1;
    }
    i=0;while i<72{
        let a=(i as f64)*0.087266463;let b=a+0.087266463;
        material(0.68,0.34,0.152,0.42);tentStrip(a,b,5.91,0.215,5.86,0.215);
        tentStrip(a,b,2.38,0.215,2.32,0.215);
        if i%3==0{tentPoint(a,5.83,0.216,0.7);tentPoint(b,5.83,0.216,0.76);tentPoint(a+0.27,4.84,0.216,0.89);}
        i+=1;
    }
}
