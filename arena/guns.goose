fn barrel(x:f64,y:f64,z:f64,r:f64,length:f64,id:i64){
    steel();sleeve(x,y,z,0.0,r,0.015,12);
    material(0.26,0.31,0.39,0.32);sleeve(x,y,z+0.015,r,r*0.91,length-0.085,12);
    weaponLight(id);sleeve(x,y,z+length-0.07,r*0.91,r*1.08,0.022,12);
    bronze();sleeve(x,y,z+length-0.048,r*1.08,r*1.08,0.046,12);
    iron();sleeve(x,y,z+length-0.002,r*1.08,r*0.72,0.002,12);
}
fn drawGun(id:i64,t:f64,kick:f64){
    if id==0{receiver();return;}
    iron();box(0.0,-0.062,0.412,0.244,0.197,0.37);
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
            barrel(x,y,0.514,0.044,0.49,2);
            weaponLight(2);box(x,y,0.308,0.023,0.023,0.033);
            i+=1;
        }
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
        weaponLight(3);sleeve(-0.141,0.18,0.444-kick*0.062,0.0,0.047,0.01,12);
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
        weaponLight(4);oval(0.0,0.055,0.756,size,size,size,0.0,0.0,12);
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
            iron();box(x,y+0.11,z,1.52,0.22,0.92);
            weaponLight(id);box(x,y+0.24,z,1.39,0.056,0.84);
            exhibit=true;exX=x;exY=y+0.93+0.12*sin(2.4*t);exZ=z;
            exC=cos(t*0.91+(i as f64));exS=sin(t*0.91+(i as f64));
            drawGun(id,t,0.0);exhibit=false;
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
fn gunFurniture(id:i64,t:f64,kick:f64){
    let slide=0.052*kick*kick;var side:f64= -1.0;
    while side<=1.0{
        let x=side*0.129;
        material(0.37,0.41,0.49,0.38);billet(x,0.106,0.368-slide,0.063,0.083,0.258,0.014);
        iron();billet(x,0.154,0.368-slide,0.052,0.018,0.231,0.007);
        var j:i64=0;
        while j<6{
            let z=0.283+0.034*(j as f64)-slide;
            material(0.42,0.443,0.486,0.36);box(x,0.166,z,0.049,0.011,0.019);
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
