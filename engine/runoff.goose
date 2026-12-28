// The 49 by 49 terrain window is a derived view. It never writes back into
// the independent world simulation. Its conservative redistribution refines
// flow over smaller slopes without changing the total volume of the patch.
var waterMass:f32[2401];var hydraulicBed:f32[2401];var drainage:f32[2401];
var catchX:i64=0;var catchZ:i64=0;var watershed:bool=false;
var hydroClock:f64= -1.0;var hydroRemainder:f64=0.0;
var rainRate:f64=0.0;var floodPeak:f64=0.0;var wetCells:i64=0;var runoffIce:f64=0.0;
var forcedRain:bool=false;var waterSteps:i64=0;
fn cellAddress(x:i64,z:i64)->i64{return ((z%49+49)%49)*49+(x%49+49)%49;}
struct WaterColumn {depth:f64,level:f64}
const sheetLift:f64=0.0015;
// Match the two triangles in emitWaterCells, including the diagonal.
fn runoffColumn(x:f64,z:f64)->WaterColumn{
    let dry=WaterColumn{depth:0.0,level:0.0};
    if !watershed || z<60.0 || wetCells==0{return dry;}
    let gx=x*0.75;let gz=(z-60.0)*0.75;
    let i=floor(gx) as i64;let j=floor(gz) as i64;
    if i<catchX+1 || i>=catchX+47 || j<catchZ+1 || j>=catchZ+47{return dry;}
    let u=gx-(i as f64);let v=gz-(j as f64);
    var a=cellAddress(i,j);let b=cellAddress(i+1,j);let c=cellAddress(i,j+1);
    var wb=u;var wc=v;
    if u+v>1.0{a=cellAddress(i+1,j+1);wb=1.0-v;wc=1.0-u;}
    let wa=1.0-wb-wc;
    let depth=wa*(waterMass[..][a] as f64)+wb*(waterMass[..][b] as f64)+wc*(waterMass[..][c] as f64);
    let bed=wa*(hydraulicBed[..][a] as f64)+wb*(hydraulicBed[..][b] as f64)+wc*(hydraulicBed[..][c] as f64);
    return WaterColumn{depth:depth,level:bed+depth+sheetLift};
}
fn runoffDepth(x:f64,z:f64)->f64{
    let column=runoffColumn(x,z);return column.depth;
}
fn downhill(i:i64,j:i64,k:f64){
    let a=waterMass[..][i] as f64;let b=waterMass[..][j] as f64;
    let head=(hydraulicBed[..][i] as f64)+a-(hydraulicBed[..][j] as f64)-b;
    let exchange=clamp(head*k,-0.224*b,0.224*a);
    drainage[i]=drainage[..][i]-(exchange as f32);
    drainage[j]=drainage[..][j]+(exchange as f32);
}
fn flowStep(dt:f64,rain:f64,loss:f64){
    let k=minf(0.21,dt*1.72)*(1.0-runoffIce);
    var z=catchZ;while z<catchZ+49{
        var x=catchX;while x<catchX+49{
            let i=cellAddress(x,z);
            if x+1<catchX+49{downhill(i,cellAddress(x+1,z),k);}
            if z+1<catchZ+49{downhill(i,cellAddress(x,z+1),k);}
            x+=1;
        }
        z+=1;
    }
    var i:i64=0;wetCells=0;floodPeak=0.0;
    while i<2401{
        let d=maxf(0.0,((waterMass[..][i]+drainage[..][i]) as f64)+dt*(rain-loss));
        waterMass[i]=d as f32;drainage[i]=0.0;
        if d>0.006{wetCells+=1;}
        floodPeak=maxf(floodPeak,d);i+=1;
    }
}
fn wetGridPoint(x:i64,z:i64,t:f64){
    let i=cellAddress(x,z);let d=waterMass[..][i] as f64;
    let y=hydraulicBed[..][i] as f64;
    let a=4.0*(x as f64)/3.0;let b=60.0+4.0*(z as f64)/3.0;
    let left=cellAddress(x-1,z);let right=cellAddress(x+1,z);
    let far=cellAddress(x,z+1);let front=cellAddress(x,z-1);
    let nx=((hydraulicBed[..][left]+waterMass[..][left]-hydraulicBed[..][right]-waterMass[..][right]) as f64)*0.375;
    let nz=((hydraulicBed[..][front]+waterMass[..][front]-hydraulicBed[..][far]-waterMass[..][far]) as f64)*0.375;
    let tilt=0.13+0.87*(1.0-sat01(d*19.0));
    let ripple=0.005*sin(t*9.38+a*11.7+b*6.28)*rainRate;
    material(nx*tilt+ripple,1.0,nz*tilt-ripple,y);
    point(a,y+d+sheetLift,b,runoffIce,d,1.0);
}
// The largest possible bank height is 11 mm. Coverage reaches one
// after another 1/78 m. Require all four samples to clear both bounds.
fn coveredCell(a:f32,b:f32,c:f32,d:f32)->bool{
    return a>=0.025 && b>=0.025 && c>=0.025 && d>=0.025;
}
fn emitWaterCells(t:f64,full:bool){
    var z=catchZ+1;while z<catchZ+47{
        var x=catchX+1;while x<catchX+47{
            let a=waterMass[..][cellAddress(x,z)];let b=waterMass[..][cellAddress(x+1,z)];
            let c=waterMass[..][cellAddress(x,z+1)];let d=waterMass[..][cellAddress(x+1,z+1)];
            if z>=0 && a+b+c+d>0.003 && coveredCell(a,b,c,d)==full{
                wetGridPoint(x,z,t);wetGridPoint(x,z+1,t);wetGridPoint(x+1,z,t);
                wetGridPoint(x+1,z,t);wetGridPoint(x,z+1,t);wetGridPoint(x+1,z+1,t);
            }
            x+=1;
        }
        z+=1;
    }
}
fn runoffMesh(t:f64){
    if !watershed || !outdoorsVisible() || wetCells==0{return;}
    surfaceMode=0.27;density=1.0;runoffStart=countV;
    emitWaterCells(t,true);shoreStart=countV;
    emitWaterCells(t,false);runoffEnd=countV;
    surfaceMode=0.0;density=18.0;
}
var hydroLane:i64=0;var hydroWorker:bool=false;
var pendingMelt:f64=0.0;var soilMoisture:f64=0.0;
