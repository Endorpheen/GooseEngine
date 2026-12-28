// Surface stores use normalized water-equivalent mass. The simulation clock
// is accelerated to follow a two-minute year. Internal transfers conserve mass.
struct SurfaceWater {snow:f64,water:f64,ice:f64}
var climate:SurfaceWater;var temperature:f64=0.0;var thermalPreview:i64=0;
var driftX:f64=0.0;var driftZ:f64=0.0;
fn thermalStep(s:SurfaceWater,air:f64,dt:f64)->SurfaceWater{
    var a=s;
    if air>0.0{
        let melt=minf(a.snow,air*0.013*dt);
        let thaw=minf(a.ice,air*0.0071*dt);
        a.snow-=melt;a.ice-=thaw;a.water+=melt+thaw;
    }else if air< -0.25{
        let freeze=minf(a.water,(-air-0.25)*0.014*dt);
        a.water-=freeze;a.ice+=freeze;
    }
    return a;
}
fn startThaw(stage:i64){
    climate=SurfaceWater{snow:0.91,water:0.0,ice:0.0};
    climate=thermalStep(climate,9.0,8.0);
    if stage==2{climate=thermalStep(climate,-11.0,7.0);}
}
fn basin(x:f64,z:f64)->Joint{
    let cx=64.0+floor((x-52.0)/24.0)*24.0;let cz=99.0+floor((z-87.0)/24.0)*24.0;
    let dx=(x-cx)/5.7;let dz=(z-cz)/4.3;
    return joint(cx,dx*dx+dz*dz,cz);
}
fn coverAt(x:f64,z:f64)->f64{
    if z<80.0{return 0.0;}
    let p=basin(x,z);
    return sat01(6.7*(climate.water+climate.ice-p.y))*sat01(1.0-groundPack);
}
fn gripAt(x:f64,z:f64)->f64{
    if z<80.0{return 1.0;}
    let freeze=climate.ice/maxf(0.00001,climate.ice+climate.water);
    let wet=maxf(coverAt(x,z),sat01(runoffDepth(x,z)*21.0));
    return clamp(1.0-0.36*groundPack-wet*(0.296+0.637*maxf(freeze,runoffIce)),0.067,1.0);
}
const basinRelief:f64=0.263;const basinLimit:f64=1.71;
fn basinHeight(x:f64,z:f64,terrain:f64)->f64{
    if z<80.0{return terrain;}
    let p=basin(x,z);
    let fade=sat01(1.88*(basinLimit-p.y));
    let water=minf(1.0,climate.water+climate.ice);
    let bowl=baseLandscape(p.x,p.z)+basinRelief*(maxf(water,p.y)-1.0);
    return terrain+(bowl-terrain)*fade;
}
fn soilPhase(x:i64,z:i64,terrain:i64,tint:i64,enabled:i64)->Ray{
    let end=fresh();let pass=fresh();pathBranch(enabled,end,pass);
    let cx=plus(lit(64.0),scale(ext(8,scale(subf(x,lit(52.0)),1.0/24.0)),24.0));
    let cz=plus(lit(99.0),scale(ext(8,scale(subf(z,lit(87.0)),1.0/24.0)),24.0));
    let d=plus(sq(scale(subf(x,cx),1.0/5.7)),sq(scale(subf(z,cz),1.0/4.3)));
    let amount=sat(plus(component(tint,0),component(tint,2)));
    let fade=sat(scale(subf(lit(basinLimit),d),1.88));
    let bowl=plus(terrainGraph(cx,cz),scale(subf(ext2(40,amount,d),lit(1.0)),basinRelief));
    let area=above(z,79.9999);
    let water=mulf(sat(scale(subf(amount,d),6.7)),inv(component(tint,1)));
    let ice=divf(component(tint,2),ext2(40,amount,lit(0.00001)));
    let output=Ray{x:branchValue(blend(terrain,bowl,fade),terrain,area),y:branchValue(water,lit(0.0),area),z:ice};
    return pathMerge(output,gray(lit(0.0)),end,pass);
}
