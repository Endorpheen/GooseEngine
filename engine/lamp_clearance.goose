// Axis-aligned bounds enclose complete groups of pane triangles. The
// distance from a lamp to their union is a lower bound on glass distance.
struct PaneBound {lo:Joint,hi:Joint}
var paneBounds:PaneBound[128];
var boundCount:i64=0;var fixedBounds:i64=0;
var boundRun:i64=0;var boundNext:i64= -1;
var lampCenter:Joint;var clearanceMode:bool=false;
var lampTests:i64=0;var clearFrames:i64=0;var clearTotal:f64=0.0;
fn beginPaneBounds(first:i64){
    boundCount=first;boundRun=0;boundNext= -1;
}
fn paneVertex(index:i64,p:Joint){
    if boundCount<0{return;}
    if index!=boundNext || boundRun==96{
        if boundRun%3!=0 || index%3!=0 || boundCount>=128{boundCount= -1;return;}
        paneBounds[boundCount]=PaneBound{lo:p,hi:p};boundCount+=1;boundRun=0;
    }
    let i=boundCount-1;let box=paneBounds[..][i];
    let lo=joint(minf(box.lo.x,p.x),minf(box.lo.y,p.y),minf(box.lo.z,p.z));
    let hi=joint(maxf(box.hi.x,p.x),maxf(box.hi.y,p.y),maxf(box.hi.z,p.z));
    paneBounds[i]=PaneBound{lo:lo,hi:hi};
    boundRun+=1;boundNext=index+1;
}
fn panePose(index:i64){
    let k=6*index;let v=posedBoxes[..];
    if clipSkin==0 || boundCount<0 || boundCount>=128 || v[k+3]<0.0 || boundRun%3!=0{
        boundCount= -1;return;
    }
    let c=joint(v[k] as f64,v[k+1] as f64,v[k+2] as f64);
    let extent=joint(v[k+3] as f64,v[k+4] as f64,v[k+5] as f64);
    paneBounds[boundCount]=PaneBound{lo:offsetJoint(c,extent,-1.0),hi:offsetJoint(c,extent,1.0)};
    boundCount+=1;boundRun=0;boundNext= -1;
}
fn lampClearance(p:Joint)->f64{
    if boundCount<0 || boundRun%3!=0{return 0.0;}
    var best:f64=4096.0*4096.0;var i:i64=0;
    while i<boundCount{
        let b=paneBounds[..][i];i+=1;
        let x=maxf(0.0,maxf(b.lo.x-p.x,p.x-b.hi.x));
        let y=maxf(0.0,maxf(b.lo.y-p.y,p.y-b.hi.y));
        let z=maxf(0.0,maxf(b.lo.z-p.z,p.z-b.hi.z));
        best=minf(best,x*x+y*y+z*z);
    }
    // Leave room for float conversion, endpoint bias and reversed segments.
    return maxf(0.0,sqrt(best)-0.005);
}
fn packLampRadius(){
    var radius:f64=0.0;
    if clearanceMode{
        radius=lampClearance(lampCenter);lampTests+=1;clearTotal+=radius;
        if radius>0.0{clearFrames+=1;}
    }
    // Only the sign is consumed by the procedural flame query.
    var value=radius+1.0;if reflectedCount==0{value= -value;}
    floatAt(matrix+120,value);
}
