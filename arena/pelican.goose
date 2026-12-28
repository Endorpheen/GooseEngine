// Curved gular pouch, hooked bill, ember horns and paired flight feathers.
fn pelican(i:i64,t:f64){
    let h=flock[..][i];if h.hp<=0{return;}
    if skinReady{posePelican(h,i,t,1);return;}
    let x=h.x;let z=h.z;let y=h.y;
    originX=x;originZ=z;rotC=h.c;rotS=h.s;modelOn=true;
    let flap=sin(12.8*t+1.2*(i as f64));let rush=maxf(0.0,sin(h.dive*8.95))*0.31;
    let shine=maxf(0.0,h.flash)*6.0;
    if bindingMesh{bindRigid(1);addTail(0.31,0.175,0.103);}
    material(0.46+shine,0.16+shine,0.28+shine,0.24);
    oval(x,y,z,0.34,0.31,0.44,0.0,0.14,10);
    if bindingMesh{bindPair(1,5,4);}
    oval(x,y+0.211,z-0.197,0.147,0.32,0.16,0.0,0.15,8);
    if bindingMesh{bindRigid(5);}
    material(0.72+shine,0.28,0.16,0.18);
    oval(x,y+0.378,z-0.29-rush,0.242,0.217,0.259,0.0,0.02,11);
    if bindingMesh{bindRigid(6);}
    material(0.89,0.23+shine,0.047,0.12);
    oval(x,y+0.118-rush*0.48,z-0.594-rush,0.209,0.236+rush*0.31,0.391,0.0,-0.36,11);
    iron();oval(x,y+0.282,z-0.642-rush,0.191,0.066,0.476,0.0,0.0,9);
    if bindingMesh{bindRigid(5);}
    material(1.37,0.69,0.12,0.07);
    oval(x,y+0.33,z-0.649-rush,0.168,0.068,0.484,0.0,0.19,11);
    oval(x,y+0.26,z-1.088-rush,0.065,0.113,0.091,0.0,-0.27,8);
    var s:f64= -1.0;
    while s<=1.0{
        if bindingMesh{bindRigid(5);}
        iron();oval(x+0.137*s,y+0.433,z-0.477-rush,0.093,0.083,0.061,s*0.036,0.05,7);
        if bindingMesh{bindRigid(7);}
        material(1.8,0.069,2.4,0.0);oval(x+0.136*s,y+0.431,z-0.524-rush,0.064,0.048,0.039,s*0.022,0.0,7);
        bronze();oval(x+s*0.186,y+0.627,z-0.279-rush,0.067,0.202,0.073,s*0.097,0.86,7);
        material(0.064,0.018,0.024,0.085);oval(x+0.137*s,y+0.433,z-0.559-rush,0.012,0.038,0.011,s*0.003,0.0,7);
        material(0.47,0.14,0.063,0.16);oval(x+s*0.154,y+0.491,z-0.51-rush,0.087,0.022,0.031,0.054*s,0.14,9);
        if bindingMesh{bindPair(5,wingRoot(s),1);}
        var r:i64=0;while r<6{
            let b=(r as f64)*0.065;surfaceMode=1.0;
            quill(x+s*0.192,y+0.27-b,z-0.229,s*(0.183+0.074*flap),-0.293+b*0.28,0.08,0.069,-0.09,0.44);r+=1;
        }
        surfaceMode=0.0;
        var j:i64=0;
        while j<7{
            if bindingMesh{bindPair(wingRoot(s),15+j+7*(wingRoot(s)-13),1);}
            let f=(j as f64)/7.0;
            surfaceMode=1.0;
            quill(x+s*0.13,y+0.044,z-0.18+0.52*f,s*(0.62+0.36*f),flap*0.39+0.31*f-0.18,0.15*f,0.111,0.45,0.49+f*0.64);
            surfaceMode=0.0;j+=1;
        }
        if bindingMesh{bindRigid(legRoot(s));}
        if bindingMesh{
            oval(x+s*0.123,y-0.314,z+0.025,0.034,0.135,0.032,s*0.02,0.0,6);
            bindRigid(legRoot(s)+2);oval(x+s*0.145,y-0.44,z-0.042,0.063,0.024,0.108,s*0.016,0.0,7);
        }
        material(1.8,0.206,0.01,0.0);
        meshTriangle(x+s*0.09,y-0.19,z,x+s*0.19,y-0.23,z+0.061,x+s*0.15,y-0.463,z-0.124);
        s+=2.0;
    }
    modelOn=false;
}
fn drawEnemies(t:f64){
    if exploring() || arrivalReady{return;}
    if active && waveNo<=3 && !bossLive{
        var i:i64=0;while i<spawned{pelican(i,t);i+=1;}
        rotC=1.0;rotS=0.0;return;
    }
    if active && !bossLive{
        let first=plumeCount;
        var j:i64=0;
        while j<32{
            let a=(j as f64)*0.19635+t*1.94;let r=0.68+0.66*entryTime;
            let c=cos(a);let s=sin(a);
            let velocity=joint(-0.66*c-1.94*r*s,0.0,-0.66*s+1.94*r*c);
            let drift=plumeDrift(velocity,joint(0.38*c,0.0,0.38*s),1.01+entryTime*1.87);
            let index=plumeCount;
            seededFlame(wardenX+r*c,bossFloor,wardenZ+r*s,0.38,drift.y,drift.x,(j as f64)*2.39996);
            if plumeCount>index{plumes[index].drift=drift.z;}
            j+=1;
        }
        if entryTime>1.55{wardenEmbers(first,t,false);return;}
    }
    originX=actors[0].x;originZ=actors[0].z;modelOn=true;
    bird(t);modelOn=false;
}
