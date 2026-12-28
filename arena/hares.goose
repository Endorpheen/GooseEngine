struct Grazer {x:f64,y:f64,z:f64,angle:f64,time:f64,wait:f64,leap:f64,dx:f64,dz:f64,vy:f64,origin:f64,react:f64,call:f64,serial:i64,goalX:f64,goalZ:f64,turnSpan:f64,facing:f64,turnBy:f64,neck:f64}
var herd:Grazer[48];var herdSize:i64=8;var drawnHares:i64=0;var inViewHares:i64=0;var forcedStorm:bool=false;var forestCamera:i64=0;var herdReady:bool=false;var landingCount:i64=0;
fn settleHare(i:i64,x:f64,z:f64){
    let h=groundHeight(x,z);let a=atan2(eyeX-x,z-eyeZ);
    herd[i]=Grazer{x:x,y:h,z:z,angle:a,time:0.0,wait:2.17+noise(x,z)*3.1,leap:0.0,dx:0.0,dz:0.0,vy:0.0,origin:h,react:0.0,call:0.32+0.73*(i as f64),serial:0,goalX:x,goalZ:z,turnSpan:0.0,facing:a,turnBy:0.0,neck:0.0};
}
fn initializeHerd(){
    if herdSize>8{
        var k:i64=0;while k<herdSize{
            let u=64.0+((k%8) as f64-3.5)*7.94;let v=108.0+((k/8) as f64)*8.55;
            var x=u;var z=v;var attempt:i64=0;
            while attempt<16 && trunkHit(x,z,1.96){
                let a=2.4*(attempt as f64)+v;x=u+cos(a)*2.12;z=v+sin(a)*2.12;attempt+=1;
            }
            settleHare(k,x,z);k+=1;
        }
        herdReady=true;return;
    }
    settleHare(0,64.0,105.0);
    var i:i64=1;while i<herdSize{
        let a=2.399963*(i as f64);let r=15.0+5.0*(i as f64);
        settleHare(i,64.0+r*sin(a),113.0+r*cos(a));i+=1;
    }
    herdReady=true;
}
fn herdStep(dt:f64){
    if eyeZ<54.0{return;}
    if !herdReady{initializeHerd();}
    groundShock=maxf(0.0,groundShock-dt*1.31);
    var q:i64=0;while q<64{prints[q].depth=maxf(0.0,prints[..][q].depth-dt*(0.003+0.018*storm+0.17*(1.0-snowDepth)));q+=1;}
    var i:i64=0;while i<herdSize{
        var a=herd[..][i];let dx=eyeX-a.x;let dz=eyeZ-a.z;let range=sqrt(dx*dx+dz*dz);
        if range>84.0{
            let angle=2.399963*(i as f64)+a.time;
            let x=eyeX+56.0*sin(angle);let z=maxf(70.0,eyeZ+56.0*cos(angle));
            if !trunkHit(x,z,1.88){settleHare(i,x,z);}else{herd[i].time=a.time+dt;}
            i+=1;continue;
        }
        a.time+=dt;a.react=maxf(0.0,a.react-dt);a.call-=dt;
        if a.call<=0.0 && range<31.0{soundAt(31,a.x,a.y+2.94,a.z,7.36);a.call=4.87+noise(a.time,a.z)*4.0;}
        if a.leap<=0.0{
            if a.turnSpan<=0.0 && a.wait<=1.24{a=chooseJump(a,i);}
            a.wait-=dt;
            if a.turnSpan>0.0{
                a.angle=a.facing+a.turnBy*settleCurve(1.0-a.wait/a.turnSpan);
                if a.wait<=0.0{a=launchHare(a,i);}
            }else{
                let turn=signedTurn(a.angle,atan2(eyeX-a.x,a.z-eyeZ));
                a.angle+=clamp(turn*1.6,-1.07,1.07)*dt;
            }
        }else{
            let step=minf(dt,a.leap);a.leap-=step;
            a.x+=a.dx*step;a.z+=a.dz*step;
            a.y=ballisticHeight(a.origin,a.vy,a.wait-a.leap);
            if a.leap<=0.0{
                a.y=groundHeight(a.x,a.z);a.react=0.95;a.wait=2.63+3.84*noise(a.x,a.z);
                landingCount+=1;pressGround(a.x,a.z,1.0);
                if range<35.0{groundShock=1.0;impactX=a.x;impactZ=a.z;soundAt(32,a.x,a.y,a.z,10.31);}
            }
        }
        let look=signedTurn(a.angle,atan2(eyeX-a.x,a.z-eyeZ));
        let aim=clamp(look,-0.67,0.67);
        a.neck+=clamp((aim-a.neck)*8.0,-2.6,2.6)*dt;
        herd[i]=a;i+=1;
    }
}
fn bakeHare(){
    beginRest(21);bindRigid(1);
    coat(0.0,1.89,0.48,1.47,1.57,2.01,-0.139,-0.052,25,4120,0.184);
    bindRamp(1,2,joint(0.0,1.93,-0.79),joint(0.0,3.04,-1.68));
    coat(0.0,2.41,-0.89,1.153,1.244,1.39,0.0,0.119,23,2792,0.198);
    bindRigid(2);coat(0.0,3.124,-1.673,1.001,1.057,1.071,0.0,0.081,27,2496,0.118);
    bindRigid(3);coat(0.0,2.689,-2.298,0.637,0.529,0.638,0.0,0.0,17,1120,0.071);
    material(0.171,0.073,0.071,0.267);oval(0.0,2.78,-2.93,0.231,0.144,0.133,0.0,-0.27,13);
    var s:f64= -1.0;while s<=1.0{
        let side=ifSide(s);bindRigid(2);
        material(0.078,0.04,0.043,0.514);oval(s*0.677,3.31,-2.434,0.233,0.205,0.161,s*0.047,-0.13,18);
        material(0.95,0.262,0.083,0.42);oval(s*0.662,3.314,-2.566,0.149,0.141,0.052,0.048*s,0.0,14);
        iron();oval(s*0.639,3.32,-2.616,0.084,0.111,0.037,0.0,0.0,12);
        material(1.87,1.75,1.43,0.1);oval(0.608*s,3.38,-2.641,0.028,0.023,0.017,0.0,0.0,8);
        bindRigid(10+side);coat(0.71*s,3.526,-2.389,0.339,0.132,0.192,-0.166*s,0.1,12,370,0.063);
        bindRigid(3);coat(0.319*s,2.556,-2.642,0.398,0.303,0.327,0.0,0.02,14,476,0.074);
        material(0.74,0.62,0.493,0.1);var k:i64=0;while k<9{
            let f=(k as f64)*0.042;
            tube(s*0.491,2.572+f*0.43,-2.861,s*(1.38+f),2.328+f*1.61,-2.534-f,0.006,5);k+=1;
        }
        bindRigid(4+side);
        coat(s*0.616,4.914,-1.328,0.394,1.729,0.224,s*0.536,0.116,21,838,0.097);
        material(0.611,0.227,0.224,-0.61);oval(s*0.694,5.114,-1.514,0.242,1.34,0.089,s*0.414,0.121,19);
        bindRigid(6+side);
        coat(1.039*s,1.476,1.219,0.753,1.227,1.201,s*0.034,0.06,17,1210,0.132);
        coat(1.19*s,0.309,0.38,0.428,0.35,1.216,0.0,0.0,14,390,0.088);
        bindRigid(8+side);
        coat(0.716*s,1.102,-1.109,0.383,0.839,0.474,0.0,-0.11,14,639,0.104);
        coat(s*0.723,0.229,-1.592,0.413,0.247,0.729,0.0,0.0,13,390,0.094);
        s+=2.0;
    }
    bindRigid(1);coat(0.0,2.012,2.352,0.636,0.608,0.649,0.03,0.135,13,737,0.17);endRest(21);
}
fn harePose(a:Grazer,id:i64){
    let t=a.time;let phase=t*2.6+(id as f64);let breath=sin(phase);
    var step=0.0;var crouch=0.0;var pivot=0.0;
    if a.leap>0.0{
        let extension=settleCurve((a.wait-a.leap)/0.17);
        step=extension*settleCurve(a.leap/0.23);crouch=1.0-extension;
    }else if a.turnSpan>0.0{
        crouch=settleCurve(1.0-a.wait/0.38);
        let u=a.wait/a.turnSpan;
        pivot=16.0*u*u*(1.0-u)*(1.0-u)*clamp(a.turnBy,-1.0,1.0);
    }
    let load=settleCurve((0.95-a.react)/0.12)*settleCurve((a.react-0.46)/0.37);
    crouch+=load*0.68;
    let turn=a.neck;
    worldRoot(a.x,a.y,a.z,cos(a.angle),sin(a.angle));let zero=joint(0.0,0.0,0.0);
    poseJoint(1,0,joint(0.0,1.0,0.0),joint(0.0,-crouch*0.23,0.0),-0.174*step+0.047*breath,0.0,0.013*sin(t),1.0+0.027*breath,1.0+0.038*breath-0.114*crouch);
    bendJoint(2,1,joint(0.0,2.27,-0.89),0.112+0.064*sin(phase*0.74)+0.15*load,turn,0.061*sin(t*1.36));
    bendJoint(3,2,joint(0.0,2.737,-2.066),-0.092*(1.0+sin(phase*5.0)),0.0,0.0);
    var s:f64= -1.0;while s<=1.0{
        let k=ifSide(s);let ear=sin(phase*1.49+s*1.93);
        bendJoint(4+k,2,joint(0.371*s,3.65,-1.57),0.144+0.192*ear+0.63*step+0.27*load,s*0.113*ear,-s*(0.135+0.16*sin(t*1.99+s)));
        let stride=s*pivot*sin(t*16.0);
        let hind=joint(0.0,0.17*maxf(0.0,stride),stride*0.21);
        let front=joint(0.0,0.14*maxf(0.0,-stride),-stride*0.17);
        poseJoint(6+k,0,joint(s*1.04,1.95,1.0),hind,step*(0.72-a.leap*0.69),0.0,0.0,1.0+crouch*0.14,1.0-0.068*crouch);
        poseJoint(8+k,0,joint(s*0.719,1.82,-1.02),front,step*0.62-0.161*load+s*0.03*breath,0.0,0.0,1.0,1.0);
        bendJoint(10+k,2,joint(s*0.65,3.49,-2.39),-0.21*ear,0.0,s*0.32*maxf(0.0,cos(phase*1.19)*22.0-21.0));
        s+=2.0;
    }
    natureKind=4;furDrift=gustAt(a.x,a.z,t)*(1.0-0.57*soilMoisture)+0.49*step+0.39*load;queueSkin(21,12,0.0);natureKind=0;
}
var furDrift:f64=0.0;
fn herdWorld(t:f64){
    drawnHares=0;inViewHares=0;
    if !herdReady{initializeHerd();}
    var i:i64=0;while i<herdSize{
        let a=herd[..][i];let dx=a.x-eyeX;let dz=a.z-eyeZ;let r=dx*dx+dz*dz;
        if (r<5776.0 || herdSize>8) && (eyeZ>60.0 || absf(eyeX+dx*(60.0-eyeZ)/maxf(0.1,dz)-64.0)<5.0){
            harePose(a,i);drawnHares+=1;
            let dy=a.y+3.1-eyeY;let h=dx*sin(yaw)+dz*cos(yaw);let d=h*cos(pitch)+dy*sin(pitch);
            if d>0.0 && absf(dx*cos(yaw)-dz*sin(yaw))<d*(width as f64)/(height as f64)/1.48 && absf(dy*cos(pitch)-h*sin(pitch))<d/1.48{inViewHares+=1;}
        }
        i+=1;
    }
    // Keep variable impact geometry after the contiguous deformation batch.
    i=0;while i<herdSize{
        let a=herd[..][i];let dx=a.x-eyeX;let dz=a.z-eyeZ;let r=dx*dx+dz*dz;
        if a.react>0.0 && r<625.0{
            var k:i64=0;while k<98{
                let b=(k as f64)*2.39996;let age=0.95-a.react;let d=1.06+age*(1.67+noise(b,a.x)*4.54);
                let x=a.x+d*cos(b);let z=a.z+d*sin(b);let y=groundHeight(x,z)+age*(noise(b,a.z)*4.92-4.9*age);
                if y>=groundHeight(x,z){
                    material(0.62+snowDepth*0.52,0.371+snowDepth*0.71,0.127+snowDepth,0.133);
                    if wetness>0.53{material(0.29,0.471,0.527,0.349);}
                    meshTriangle(x-0.044,y,z,x+0.058,y+0.034,z+0.021,x,y+0.071,z-0.053);
                }
                k+=1;
            }
        }
        i+=1;
    }
}
fn clearLanding(id:i64,x:f64,z:f64)->bool{
    if z<=70.0 || absf(eyeX-x)+absf(eyeZ-z)<=4.6{return false;}
    var i:i64=0;while i<herdSize{
        let other=herd[..][i];i+=1;if i-1==id{continue;}
        if absf(other.x-x)+absf(other.z-z)<5.4{return false;}
        if other.turnSpan>0.0 || other.leap>0.0{
            if absf(other.goalX-x)+absf(other.goalZ-z)<5.4{return false;}
        }
    }
    return true;
}
fn chooseJump(animal:Grazer,id:i64)->Grazer{
    var a=animal;var j:i64=0;a.serial+=1;
    while j<12{
        let phase=a.angle+((j as f64)-0.07)*2.39996+sin(a.time+a.wait)*0.71;
        let dist=4.2+noise(phase,a.x)*4.39;
        a.goalX=a.x+dist*sin(phase);a.goalZ=a.z-dist*cos(phase);
        var clear=clearLanding(id,a.goalX,a.goalZ);
        var k:i64=1;while k<=5 && clear{
            let f=(k as f64)*0.2;
            if trunkHit(a.x+(a.goalX-a.x)*f,a.z+(a.goalZ-a.z)*f,1.75){clear=false;}k+=1;
        }
        if clear{
            a.turnSpan=a.wait;a.facing=a.angle;
            a.turnBy=signedTurn(a.angle,atan2(a.goalX-a.x,a.z-a.goalZ));
            return a;
        }
        j+=1;
    }
    a.wait=2.55;return a;
}
fn launchHare(animal:Grazer,id:i64)->Grazer{
    var a=animal;a.turnSpan=0.0;
    if !clearLanding(id,a.goalX,a.goalZ){a.wait=1.6;return a;}
    // Store both timers before any further calls (FG-GE-012).
    a.origin=a.y;a.wait=1.09+0.22*noise(a.goalX,a.goalZ);a.leap=a.wait;
    a.dx=(a.goalX-a.x)/a.wait;a.dz=(a.goalZ-a.z)/a.wait;
    let rise=groundHeight(a.goalX,a.goalZ)-a.origin;
    a.vy=ballisticSpeed(rise,a.wait);
    return a;
}
