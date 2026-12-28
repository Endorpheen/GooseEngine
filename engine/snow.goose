// Deposition on porous ground, mobile branches and warm fur has distinct
// time constants. Settling, wind stripping and thaw all use elapsed seconds.
var groundPack:f64=0.0;var branchPack:f64=0.0;var coatPack:f64=0.0;
var previousClimate:f64= -1.0;
fn settleSnow(t:f64){
    if previousClimate<0.0 || previousClimate>t{
        groundPack=snowDepth*0.68;branchPack=snowDepth*0.4;coatPack=snowDepth*0.17;previousClimate=t;
        climate=SurfaceWater{snow:groundPack,water:0.0,ice:0.0};
        if thermalPreview!=0{startThaw(thermalPreview);}
    }
    let dt=clamp(t-previousClimate,0.0,0.12);previousClimate=t;
    let deposit=storm*snowDepth;let melt=1.0-snowDepth;
    climate.snow=sat01(climate.snow+dt*deposit*0.053);
    climate.water=sat01(climate.water);
    let prevWater=climate.water;
    climate=thermalStep(climate,temperature,dt);
    if thermalPreview==0{
        let released=maxf(0.0,climate.water-prevWater)*0.63;
        climate.water-=released;pendingMelt+=released*0.115;
    }
    climate.water=maxf(0.0,climate.water-dt*(0.002+maxf(0.0,temperature)*0.00041));
    groundPack=climate.snow;
    branchPack=sat01(branchPack+dt*(deposit*0.13-melt*0.152-0.027*absf(breeze)*branchPack));
    coatPack=sat01(coatPack+dt*(deposit*0.087-coatPack*(0.127+0.078*groundShock+0.084*melt)));
}
fn wrapCell(x:f64,r:f64)->f64{return x-2.0*r*floor((x+r)/(2.0*r));}
fn snowVolume(t:f64){
    if snowDepth<0.01 || storm<=0.01{return;}
    let c=cos(yaw);let s=sin(yaw);let u=sin(pitch);let v=cos(pitch);
    let load=storm*snowDepth;var i:i64=0;let count=(load*4700.0) as i64;
    let gust=1.47*sin(t*1.17)-0.58*cos(t*3.1);
    let draft=t*(1.9+3.1*storm)+gust;
    surfaceMode=5.0;density=1.0;
    while i<count{
        let k=i as f64;let f=noise(k,9.3);let g=noise(1.71,k);
        let y=wrapCell(36.0*noise(k,3.8)-t*(1.13+1.57*f)-eyeY,14.0);
        let z=wrapCell(47.0*g-eyeZ+sin(0.72*y+t*0.89+f*7.9)*1.74,21.0);
        let x=wrapCell(47.0*noise(k,2.1)-eyeX+draft+sin(y*0.43+t+z*0.15)*2.21,21.0);
        let h=x*s+z*c;let d=h*v+y*u;let side=x*c-z*s;
        if d>0.35 && absf(side)<d*1.39 && absf(v*y-u*h)<d*0.74 && y+eyeY>groundHeight(eyeX+x,eyeZ+z){
            let r=0.01+0.032*f*f;let a=t*(1.1+g)+k*1.51;
            let ca=cos(a)*r;let sa=sin(a)*r;
            let ax=c*ca-s*u*sa;let ay=sa*v;let az= -s*ca-c*u*sa;
            let bx= -c*sa-s*u*ca;let by=ca*v;let bz=s*sa-c*u*ca;
            let px=eyeX+x;let py=eyeY+y;let pz=eyeZ+z;
            material(0.36+0.52*f,0.56+0.37*f,0.79+0.21*f,sat01((d-0.35)*0.77)*sat01((21.0-d)*0.18));
            point(px-ax-bx,py-ay-by,pz-az-bz,-1.0,-1.0,1.0);
            point(px+ax-bx,py+ay-by,pz+az-bz,1.0,-1.0,1.0);
            point(px+ax+bx,py+ay+by,pz+az+bz,1.0,1.0,1.0);
            point(px+ax+bx,py+ay+by,pz+az+bz,1.0,1.0,1.0);
            point(px-ax+bx,py-ay+by,pz-az+bz,-1.0,1.0,1.0);
            point(px-ax-bx,py-ay-by,pz-az-bz,-1.0,-1.0,1.0);
        }
        i+=1;
    }
    density=18.0;surfaceMode=0.0;
}
fn crystalBranch(extra:i64){
    let active=fresh();let next=fresh();let flake=above(component(22,3),4.5);
    op(3,247);word(next);word(0);op(4,250);word(flake);word(active);word(next);op(2,248);word(active);
    let x=component(22,0);let y=component(22,1);
    let r2=plus(sq(x),sq(y));let aperture=ease(sat(inv(r2)));
    let distance=ext2(37,ext(4,x),ext(4,subf(scale(ext(4,x),0.5),scale(ext(4,y),0.8660254))));
    let arm=falloff(scale(sq(distance),318.0));
    let rim=falloff(scale(sq(subf(r2,lit(0.36))),58.0));
    let shape=plus(lit(0.19),plus(scale(arm,0.72),scale(rim,0.09)));
    let rain=above(component(22,3),5.24);
    let profile=branchValue(scale(sat(inv(sq(y))),0.56),shape,rain);
    let opacity=mulf(mulf(component(22,2),aperture),profile);
    let day=sat(scale(orbitalDay(component(pushRow(4),3)),2.0));
    let rgb=times3(unpackRay(21),mulf(opacity,plus(lit(0.19),scale(day,1.05))));
    save4(13,vector(rgb.x,rgb.y,rgb.z,opacity));
    if extra==1{save4(3100,vector(lit(0.0),lit(0.0),lit(0.0),opacity));}
    op(1,253);op(2,248);word(next);
}
