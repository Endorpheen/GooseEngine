// Parametric slab clipping. Results in [0,1] are on the supplied segment.
fn cast(x:f64,y:f64,z:f64,dx:f64,dy:f64,dz:f64,r:f64)->f64{
    var t:f64=1.0;var i:i64=0;
    var ix:f64=0.0;var iy:f64=0.0;var iz:f64=0.0;
    if absf(dx)>0.0000001{ix=1.0/dx;}
    if absf(dy)>0.0000001{iy=1.0/dy;}
    if absf(dz)>0.0000001{iz=1.0/dz;}
    while i<total{
        let j=i;i+=1;
        let a=solids[..][j].x-x;let w=solids[..][j].w+r;
        if absf(a)>w+absf(dx){continue;}
        let b=solids[..][j].y-y;let h=solids[..][j].h+r;
        if absf(b)>h+absf(dy){continue;}
        let c=solids[..][j].z-z;let d=solids[..][j].d+r;
        if absf(c)>d+absf(dz){continue;}
        var first:f64=0.0;var last=t;
        if ix!=0.0{
            let u=a*ix;let v=w*absf(ix);first=maxf(first,u-v);last=minf(last,u+v);
        }
        if iy!=0.0{
            let u=b*iy;let v=h*absf(iy);first=maxf(first,u-v);last=minf(last,u+v);
        }
        if iz!=0.0{
            let u=c*iz;let v=d*absf(iz);first=maxf(first,u-v);last=minf(last,u+v);
        }
        if first<=last{t=first;}
    }
    return castDoors(x,y,z,dx,dy,dz,r,t);
}
// Half-metre cells for a hovering actor. Obstacles are expanded by body radius.
var blocked:bool[66528];
var altitude:f64[66528];
var route:i32[66528];
var frontier:i32[66528];
var queued:i64=0;
var goalCell:i64= -1;
fn cell(x:f64,z:f64)->i64{
    return (clamp(floor(2.0*x+60.0),0.0,263.0) as i64)+264*(clamp(floor(2.0*z+128.0),0.0,251.0) as i64);
}
fn gridX(q:i64)->f64{return ((q%264) as f64)*0.5-29.75;}
fn gridZ(q:i64)->f64{return ((q/264) as f64)*0.5-63.75;}
fn bakeNavigation(){
    goalCell= -1;
    var i:i64=0;
    while i<66528 {blocked[i]=false;altitude[i]=0.0;route[i]= -1;i+=1;}
    i=0;
    while i<total{
        let s=solids[..][i];i+=1;
        let top=s.y+s.h;
        if top<0.02 || (top>6.01 && s.y-s.h>=3.19) || s.y-s.h>=5.91{continue;}
        let floorTile=top<1.01 || (top<=6.01 && (s.h<=0.23 || s.w<=0.26 || s.d<=0.17));
        var radius:f64=0.76;
        if floorTile{radius=0.3;}
        let a=cell(s.x-s.w-radius,s.z-s.d-radius);
        let b=cell(s.x+s.w+radius,s.z+s.d+radius);
        var row=a/264;
        while row<=b/264{
            var j=a%264;
            while j<=b%264{
                let q=row*264+j;
                if floorTile{altitude[q]=maxf(altitude[..][q],top);}else{blocked[q]=true;}
                j+=1;
            }
            row+=1;
        }
    }
}
fn visitCell(from:i64,to:i64){
    if to<0 || to>=66528 || blocked[..][to] || route[..][to]>=0{return;}
    route[to]=from as i32;frontier[queued]=to as i32;queued+=1;
}
fn findRoute(x:f64,z:f64){
    let target=cell(x,z);
    if target==goalCell{return;}
    let began=now();
    goalCell=target;
    var best:f64=100000.0;var goal=target;
    var i:i64=0;
    while i<66528{
        route[i]= -1;
        if blocked[..][target] && !blocked[..][i]{
            let dx=gridX(i)-x;let dz=gridZ(i)-z;let dist=dx*dx+dz*dz;
            if dist<best{best=dist;goal=i;}
        }
        i+=1;
    }
    queued=0;visitCell(goal,goal);
    var head:i64=0;
    while head<queued{
        let cur=frontier[..][head] as i64;head+=1;
        if cur%264>0{visitCell(cur,cur-1);}
        if cur%264<263{visitCell(cur,cur+1);}
        visitCell(cur,cur+264);visitCell(cur,cur-264);
    }
    lastRoute=now()-began;routePeak=maxf(routePeak,lastRoute);routes+=1;
}
fn waypoint(at:i64)->i64{
    if route[..][at]<0{return at;}
    var q=route[..][at] as i64;var i:i64=0;
    while i<3{
        let b=route[..][q] as i64;
        if b==q{break;}
        let mid=cell((gridX(at)+gridX(b))*0.5,(gridZ(at)+gridZ(b))*0.5);
        if blocked[..][mid] || blocked[..][at/264*264+b%264] || blocked[..][b/264*264+at%264]{break;}
        q=b;i+=1;
    }
    return q;
}
