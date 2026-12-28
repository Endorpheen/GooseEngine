fn barrel(x:f64,y:f64,z:f64,r:f64,length:f64,id:i64){
    steel();sleeve(x,y,z,0.0,r,0.015,12);
    material(0.26,0.31,0.39,0.32);sleeve(x,y,z+0.015,r,r*0.91,length-0.085,12);
    weaponLight(id);sleeve(x,y,z+length-0.07,r*0.91,r*1.08,0.022,12);
    bronze();sleeve(x,y,z+length-0.048,r*1.08,r*1.08,0.046,12);
    iron();sleeve(x,y,z+length-0.002,r*1.08,r*0.72,0.002,12);
    if machinedProp{
        let lip=z+length;let recess=r*1.26;
        material(0.095,0.102,0.125,0.32);sleeve(x,y,lip-recess,r*0.68,r*0.72,recess,12);
        iron();sleeve(x,y,lip-recess-0.007,0.0,r*0.68,0.007,12);
    }
    if localMesh || machinedProp{
        // A turned retaining collar follows the barrel taper. Both
        // shoulders terminate inside the tube to avoid coplanar faces.
        let at=z+0.015+(length-0.085)*0.43;
        let lip=r*1.025;
        iron();sleeve(x,y,at,r*0.947,lip,0.006,16);
        material(0.45,0.49,0.54,0.418);sleeve(x,y,at+0.006,lip,lip,0.012,16);
        iron();sleeve(x,y,at+0.018,lip,r*0.936,0.006,16);
    }
}
fn drawGun(id:i64,t:f64,kick:f64){
    if id==0{receiver();return;}
    if machinedProp{rackChassis(id);}else{iron();box(0.0,-0.062,0.412,0.244,0.197,0.37);}
    bronze();box(0.0,-0.144,0.427,0.172,0.16,0.091);
    if id==1{
        var s:f64= -1.0;while s<=1.0{
            let z=0.308-s*kick*0.047;barrel(0.09*s,0.043,z,0.088,0.744,1);
            weaponLight(1);box(0.09*s,0.133,z+0.202,0.026,0.016,0.29);
            s+=2.0;
        }
        bronze();box(0.0,-0.012,0.697-kick*0.143,0.385,0.093,0.121);
        steel();box(0.0,0.092,0.417,0.067,0.123,0.28);
        weaponLight(1);box(0.0,0.156,0.417,0.035,0.009,0.2);
    }else if id==2{
        let spin=t*1.26+kick*0.98;
        steel();sleeve(0.0,0.0,0.29,0.0,0.162,0.05,16);sleeve(0.0,0.0,0.34,0.162,0.161,0.18,16);
        var i:i64=0;
        while i<6{
            let a=(i as f64)*1.04719755+spin;
            let x=0.113*cos(a);let y=0.113*sin(a);
            if bindingMesh{bindRigid(i+1);}
            barrel(x,y,0.514,0.044,0.49,2);
            weaponLight(2);box(x,y,0.308,0.023,0.023,0.033);
            i+=1;
        }
        if bindingMesh{bindRigid(0);}
        iron();sleeve(0.0,0.0,0.779,0.169,0.166,0.058,16);
        weaponLight(2);sleeve(0.0,0.0,0.837,0.167,0.167,0.019,16);
    }else if id==3{
        barrel(0.0,0.0,0.244,0.158,0.914,3);
        var i:i64=0;while i<5{
            let z=0.326+0.126*(i as f64);
            bronze();sleeve(0.0,0.0,z,0.173,0.177,0.045,12);
            weaponLight(3);sleeve(0.0,0.0,z+0.045,0.177,0.173,0.012,12);i+=1;
        }
        iron();box(-0.141,0.116,0.658,0.087,0.12,0.35);
        barrel(-0.141,0.18,0.456-kick*0.062,0.058,0.36,3);
        let scope=0.444-kick*0.062;
        if localMesh || machinedProp{
            // Seat the exit pupil inside a bevel and a stepped eyecup.
            iron();sleeve(-0.141,0.18,scope,0.041,0.057,0.003,16);
            steel();sleeve(-0.141,0.18,scope+0.003,0.057,0.061,0.004,16);
            iron();sleeve(-0.141,0.18,scope+0.007,0.061,0.061,0.024,16);
            bronze();sleeve(-0.141,0.18,scope+0.031,0.061,0.057,0.004,16);
            material(0.36,0.063,0.036,0.25);
            sleeve(-0.141,0.18,scope,0.041,0.023,0.009,16);
            weaponLight(3);sleeve(-0.141,0.18,scope+0.005,0.0,0.023,0.004,16);
        }else{weaponLight(3);sleeve(-0.141,0.18,scope,0.0,0.047,0.01,12);}
    }else{
        bronze();sleeve(0.0,0.0,0.297,0.063,0.171,0.106,16);
        var i:i64=0;
        while i<4{
            let a=0.7854+(i as f64)*1.570796;
            let r=0.143+0.061*kick;
            let x=r*cos(a);let y=r*sin(a);
            steel();box(x,y,0.7,0.078,0.072,0.64);
            bronze();box(x,y,0.98,0.101,0.108,0.149);
            weaponLight(4);box(x*0.74,y*0.74,0.72,0.027,0.032,0.51);i+=1;
        }
        let size=0.102+0.012*sin(t*9.0);
        if bindingMesh{bindRigid(1);}
        weaponLight(4);oval(0.0,0.055,0.756,size,size,size,0.0,0.0,12);
        if bindingMesh{bindRigid(0);}
        iron();sleeve(0.0,0.0,0.426,0.189,0.189,0.031,16);
    }
}
fn drawProjectile(i:i64,t:f64){
    let p=actors[..][i];let id=shotType[..][i];
    weaponLight(id);
    if id==0{oval(p.x,p.y,p.z,0.085,0.085,0.085,0.0,0.0,6);}
    if id==1 || id==2{
        var length:f64=0.003;if id==2{length=0.009;}
        beam(p.x,p.y,p.z,p.x-p.vx*length,p.y-p.vy*length,p.z-p.vz*length,0.023);
    }
    if id==3{
        iron();oval(p.x,p.y,p.z,0.118,0.118,0.173,0.0,0.0,8);
        flame(p.x-p.vx*0.016,p.y-p.vy*0.016-0.112,p.z-p.vz*0.016,0.153,0.39,0.068);
    }
    if id==4{
        oval(p.x,p.y,p.z,0.198,0.198,0.198,0.0,0.0,10);
        var j:i64=0;while j<9{
            let a=(j as f64)*0.69813+t*19.0;
            beam(p.x+cos(a)*0.32,p.y+sin(a)*0.32,p.z,p.x+cos(a+0.55)*0.32,p.y+sin(a+0.55)*0.32,p.z+0.073,0.016);j+=1;
        }
    }
}
fn weaponRacks(t:f64){
    var i:i64=0;
    while i<8{
        if racks[..][i]<=0.0{
            let x=rackX(i);let z=rackZ(i);let y=rackY(i);let id=1+i%4;
            if dockPanels{dockSignal(joint(x,y,z),1.52,0.92,0.249,id);}else{
                iron();box(x,y+0.11,z,1.52,0.22,0.92);
                weaponLight(id);box(x,y+0.24,z,1.39,0.056,0.84);
            }
            let h=y+0.93+0.12*sin(2.4*t);let angle=t*0.91+(i as f64);
            if gpuRacks && skinReady{poseRack(id,joint(x,h,z),angle,t);}
            else{
                exhibit=true;exX=x;exY=h;exZ=z;exC=cos(angle);exS=sin(angle);
                rackMesh(id,t);exhibit=false;
            }
        }
        i+=1;
    }
}
fn gunHUD(){
    rect(1285,735,259,51,0x0d1118);
    labelAt(1289,747,weaponName(equipped),3,hueOf(equipped));
    labelAt(1289,774,ammoName(equipped),1,0xf5edcd);
    var i:i64=0;while i<5{
        let x=686+47*i;var col:i64=0x5c6366;if unlocked[..][i]{col=hueOf(i);}
        rect(x,832,40,29,0x14151d);number(x+14,839,i+1,2,col);
        if i==equipped{rect(x,827,40,4,col);}
        i+=1;
    }
}
// Hex socket with a recessed floor and a bright sloping rim.
fn socketHead(x:f64,y:f64,z:f64){hexSocket(x,y,z,1.0);}
fn hexSocket(x:f64,y:f64,z:f64,size:f64){
    var i:i64=0;while i<6{
        let a=(i as f64)*1.047197551;let b=a+1.047197551;
        let c=cos(a);let s=sin(a);let d=cos(b);let e=sin(b);
        let r=0.0058*size;let h=0.0031*size;
        material(0.55,0.546,0.521,0.41);
        meshTriangle(x+r*c,y,z+r*s,x+h*c,y+0.0016*size,z+h*s,x+r*d,y,z+r*e);
        meshTriangle(x+r*d,y,z+r*e,x+h*c,y+0.0016*size,z+h*s,x+h*d,y+0.0016*size,z+h*e);
        iron();face(x+h*c,y,z+h*s,h*(d-c),0.0,h*(e-s),0.0,0.0016*size,0.0,0.68);
        meshTriangle(x,y+0.00015*size,z,x+h*c,y+0.00015*size,z+h*s,x+h*d,y+0.00015*size,z+h*e);
        i+=1;
    }
}
fn gunFurniture(id:i64,t:f64,kick:f64){
    let slide=0.052*kick*kick;var side:f64= -1.0;
    while side<=1.0{
        let x=side*0.129;
        material(0.37,0.41,0.49,0.38);billet(x,0.106,0.368-slide,0.063,0.083,0.258,0.014);
        iron();billet(x,0.154,0.368-slide,0.052,0.018,0.231,0.007);
        var j:i64=0;
        while j<6{
            let z=0.283+0.034*(j as f64)-slide;
            material(0.42,0.443,0.486,0.36);billet(x,0.166,z,0.049,0.011,0.019,0.004);
            if j==0 || j==5{socketHead(x,0.1715,z);}
            else{
                iron();billet(x,0.1717,z,0.026,0.001,0.0032,0.0004);
            }
            j+=1;
        }
        bronze();sleeve(x,0.11,0.226-slide,0.021,0.021,0.017,6);
        steel();sleeve(x,0.11,0.224-slide,0.011,0.021,0.002,6);
        iron();sleeve(x,0.11,0.224-slide,0.0,0.011,0.001,6);
        weaponLight(id);box(side*0.088,0.139,0.38-slide,0.008,0.011,0.15);
        side+=2.0;
    }
    if id==0{
        material(0.198,0.228,0.263,0.295);
        billet(0.0,0.154,0.514,0.134,0.052,0.032,0.014);
        var i:i64=0;while i<3{
            weaponLight(0);box(-0.027+0.027*(i as f64),0.178,0.495,0.012,0.008,0.009);i+=1;
        }
        bronze();tube(-0.122,0.127,0.476,-0.061,0.12,0.723,0.013,8);
        steel();tube(-0.13,0.094,0.474,-0.064,0.085,0.814,0.018,9);
    }
}

var gpuRacks:bool=true;var rackDetail:bool=true;
fn rackMesh(id:i64,t:f64){
    machinedProp=rackDetail;
    drawGun(id,t,0.0);
    if rackDetail{gunFurniture(id,t,0.0);}
    machinedProp=false;
}
fn bakeRacks(){
    var id:i64=1;while id<=4{
        beginRest(32+id);bindRigid(0);rackMesh(id,0.0);endRest(32+id);
        id+=1;
    }
}
fn rackRoot(p:Joint,angle:f64)->Transform{
    let c=1.48*cos(angle);let s=1.48*sin(angle);
    return Transform{u:joint(c,0.0,s),v:joint(0.0,1.48,0.0),w:joint(-s,0.0,c),p:joint(p.x+0.67*s,p.y,p.z-0.67*c)};
}
fn rackJoints(id:i64,p:Joint,angle:f64,t:f64)->i64{
    let root=rackRoot(p,angle);transforms[0]=root;
    var bones:i64=1;
    if id==2{
        // Orbit the barrel axes while keeping each feed block upright.
        bones=7;var j:i64=0;while j<6{
            let a=(j as f64)*1.04719755;let b=a+t*1.26;
            let shift=joint(0.113*(cos(b)-cos(a)),0.113*(sin(b)-sin(a)),0.0);
            var barrelPose=root;barrelPose.p=transformed(root,shift);
            transforms[j+1]=barrelPose;j+=1;
        }
    }
    if id==4{
        bones=2;
        let center=joint(0.0,0.055,0.756);
        let k=(0.102+0.012*sin(t*9.0))/0.102;
        let zero=joint(0.0,0.0,0.0);
        transforms[1]=Transform{u:offsetJoint(zero,root.u,k),v:offsetJoint(zero,root.v,k),w:offsetJoint(zero,root.w,k),p:transformed(root,offsetJoint(zero,center,1.0-k))};
    }
    return bones;
}
fn poseRack(id:i64,p:Joint,angle:f64,t:f64){
    let bones=rackJoints(id,p,angle,t);queueSkin(32+id,bones,0.0);
}

// World pickups are visible from below and behind. Close the receiver,
// tie the rail mounts into the shell and seat the grip above the pedestal.
fn rackChassis(id:i64){
    iron();billet(0.0,-0.052,0.399,0.255,0.219,0.392,0.043);
    material(0.382,0.402,0.473,0.427);billet(0.0,0.026,0.323,0.289,0.202,0.224,0.043);
    bronze();billet(0.0,0.021,0.203,0.24,0.162,0.024,0.032);
    iron();billet(0.0,0.021,0.177,0.218,0.143,0.036,0.029);
    weaponLight(id);billet(0.0,0.034,0.156,0.127,0.014,0.009,0.004);
    var sign:f64= -1.0;while sign<=1.0{
        let x=0.132*sign;
        coldSteel();billet(x,-0.047,0.394,0.025,0.155,0.321,0.011);
        var j:i64=0;while j<6{
            iron();billet(sign*0.146,-0.047,0.302+0.036*(j as f64),0.012,0.098,0.019,0.005);
            j+=1;
        }
        bronze();tube(0.098*sign,-0.121,0.509,0.073*sign,-0.244,0.425,0.014,8);
        steel();tube(0.073*sign,-0.244,0.425,0.061*sign,-0.249,0.268,0.013,8);
        sign+=2.0;
    }
    let p=joint(0.0,0.0,0.265);
    let heel=section(-0.334,0.056,0.072,0.0);
    bronze();var a=finishedBand(p,heel,section(-0.321,0.064,0.084,0.0),12,0.55);
    iron();a=loftBand(p,a,section(-0.295,0.061,0.077,0.0),12);
    var i:i64=0;while i<5{
        let h= -0.295+0.031*(i as f64);
        material(0.211,0.201,0.193,0.148);a=loftBand(p,a,section(h+0.021,0.063,0.083,0.0),12);
        iron();a=loftBand(p,a,section(h+0.031,0.058,0.075,0.0),12);
        i+=1;
    }
    steel();billet(0.0,-0.327,0.265,0.096,0.016,0.126,0.006);
}
