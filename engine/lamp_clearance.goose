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

// Collect complete, opaque, vertical rectangles from the static triangle
// stream. A missing candidate only costs an opportunity to skip traversal.
struct LampWall {u:f64,y:f64,z:f64,w:f64,h:f64,swap:bool}
var lampWalls:LampWall[512];var wallCount:i64=0;var wallFrames:i64=0;
var wallTest:bool=false;
fn scanLampWalls(v:const f32[:],count:i64){
    var i:i64=0;
    while i+6<=count && wallCount<lampWalls.len{
        let a=i*12;i+=3;
        let y=v[a+1] as f64;let top=v[a+25] as f64;
        if top-y<2.0 || absf(y)>512.0 || absf(top)>512.0{continue;}
        var along:i64=0;if v[a]==v[a+12]{along=2;}
        let across=2-along;
        let left=v[a+along] as f64;let right=v[a+12+along] as f64;
        let plane=v[a+across] as f64;
        if right-left<2.0 || absf(left)>512.0 || absf(right)>512.0 || absf(plane)>512.0{continue;}
        var j:i64=0;while j<6{
            let k=a+j*12;var u=left;var h=y;
            if j==1 || j>=4{u=right;}
            if j==2 || j==3 || j==5{h=top;}
            if v[k+along]!=u || v[k+1]!=h || v[k+across]!=plane || !(v[k+11]>= -2.49){break;}
            j+=1;
        }
        if j==6{
            lampWalls[wallCount]=LampWall{u:(left+right)*0.5,y:(y+top)*0.5,z:plane,w:(right-left)*0.5,h:(top-y)*0.5,swap:along==2};
            wallCount+=1;i+=3;
        }
    }
}
// Rank by angular margin around the lamp-to-camera segment. Selection
// affects performance only. The shader checks each actual biased segment.
fn wallScore(b:LampWall,p:Joint,eye:Joint)->f64{
    var u=p.x;var z=p.z;var dest=eye.x;var depth=eye.z;
    if b.swap{u=p.z;z=p.x;dest=eye.z;depth=eye.x;}
    let dist=absf(b.z-z);
    if dist<0.5 || absf(depth-z)<4.0{return 0.0;}
    let f=(b.z-z)/(depth-z);if f<=0.0 || f>=1.0{return 0.0;}
    let du=b.w-absf(u+f*(dest-u)-b.u);let dy=b.h-absf(p.y+f*(eye.y-p.y)-b.y);
    return maxf(0.0,minf(du,dy))/dist;
}
// Sort once by normal axis and plane. Keep source indices for exact ties.
var wallOrder:i64[512];var wallSplit:i64=0;
var wallCandidates:i64=0;var wallSearches:i64=0;var indexedWalls:bool=true;
fn indexWalls(){
    wallSplit=0;wallCandidates=0;wallSearches=0;
    var i:i64=0;while i<wallCount{
        let b=lampWalls[..][i];if !b.swap{wallSplit+=1;}
        var j=i;while j>0{
            let id=wallOrder[..][j-1];let a=lampWalls[..][id];
            if a.swap==b.swap{if a.z<=b.z{break;}}else if !a.swap{break;}
            wallOrder[j]=id;j-=1;
        }
        wallOrder[j]=i;i+=1;
    }
}
fn rankWalls(p:Joint,eye:Joint)->i64{
    if wallCount==0{return -1;}
    var score=0.0;var best:i64= -1;
    var axis:i64=0;while axis<2{
        var start:i64=0;var stop=wallSplit;var a=p.z;var b=eye.z;
        if axis==1{start=wallSplit;stop=wallCount;a=p.x;b=eye.x;}
        axis+=1;
        if absf(a-b)<4.0{continue;}
        let low=minf(a,b);let high=maxf(a,b);
        var end=stop;while start<end{
            let mid=(start+end)/2;
            if lampWalls[..][wallOrder[..][mid]].z<=low{start=mid+1;}else{end=mid;}
        }
        while start<stop{
            let id=wallOrder[..][start];let wall=lampWalls[..][id];
            if wall.z>=high{break;}
            start+=1;wallCandidates+=1;
            let s=wallScore(wall,p,eye);
            if s>score || (s==score && id<best){score=s;best=id;}
        }
    }
    return best;
}
fn scanWallScores(p:Joint,eye:Joint)->i64{
    var score=0.0;var best:i64= -1;
    var i:i64=0;while i<wallCount{
        let s=wallScore(lampWalls[..][i],p,eye);
        if s>score{score=s;best=i;}i+=1;
    }
    wallCandidates+=wallCount;return best;
}
fn selectLampWall(){
    let eye=joint(eyeX,eyeY,eyeZ);wallSearches+=1;
    var best:i64= -1;
    if indexedWalls{best=rankWalls(lampCenter,eye);}else{best=scanWallScores(lampCenter,eye);}
    var i:i64=8;while i<16{lightRecords[i]=0.0;i+=1;}
    if best<0{return;}
    let b=lampWalls[..][best];wallFrames+=1;
    lightRecords[8]=b.u as f32;lightRecords[9]=b.y as f32;lightRecords[10]=b.z as f32;
    if b.swap{lightRecords[11]=1.0;}
    lightRecords[12]=(b.w-0.01) as f32;lightRecords[13]=(b.h-0.01) as f32;
}
// Test the original segment before any secondary-ray reversal. Keep a
// centimetre around edges and at least one percent at both endpoints.
fn behindLampWall(origin:Ray,segment:Ray)->i64{
    let b=lightRow(45);let extent=lightRow(46);
    let swap=above(component(b,3),0.5);
    let z=branchValue(origin.x,origin.z,swap);let u=branchValue(origin.z,origin.x,swap);
    let dz=branchValue(segment.x,segment.z,swap);let du=branchValue(segment.z,segment.x,swap);
    let time=divf(subf(component(b,2),z),branchValue(dz,lit(1.0),above(ext(4,dz),1.0)));
    let dx=ext(4,subf(plus(u,mulf(du,time)),component(b,0)));
    let dy=ext(4,subf(plus(origin.y,mulf(segment.y,time)),component(b,1)));
    let room=ext2(37,subf(component(extent,0),dx),subf(component(extent,1),dy));
    let inside=ext2(37,subf(lit(0.49),ext(4,subf(time,lit(0.5)))),subf(ext(4,dz),lit(1.0)));
    // Fall back for long or grazing segments to bound projection error.
    let span=dp(segment,segment);
    let stable=ext2(37,subf(lit(262144.0),span),subf(scale(sq(dz),400.0),span));
    let enabled=ext2(37,stable,subf(lit(0.5),component(lightRow(43),0)));
    return above(ext2(37,enabled,ext2(37,inside,room)),0.0);
}

// Both inputs are uniform across the draw. Projectors own the same rows
// when active. Only evaluate the segment test for a selected rectangle.
fn wallDemand(origin:Ray,segment:Ray,demand:i64)->i64{
    if !indexedWalls{return branchValue(lit(0.0),demand,behindLampWall(origin,segment));}
    let enabled=above(ext2(37,component(lightRow(46),0),subf(lit(0.5),component(lightRow(43),0))),0.0);
    let yes=fresh();let no=fresh();let done=fresh();
    op(3,247);word(done);word(2);op(4,250);word(enabled);word(yes);word(no);
    op(2,248);word(yes);
    let filtered=branchValue(lit(0.0),demand,behindLampWall(origin,segment));
    op(2,249);word(done);op(2,248);word(no);op(2,249);word(done);
    op(2,248);word(done);let result=fresh();
    op(7,245);word(3);word(result);word(filtered);word(yes);word(demand);word(no);
    return result;
}

// Keep separate glass bounds for rigid parts of a skinned model. A single
// box around an open pair of doors would also enclose the empty aperture.
var paneRig:bool=false;var paneParts:i64[37];var paneBones:i64[296];
var paneLocal:PaneBound[296];var panePoses:i64=0;
var paneCorner:i64=0;var paneJoint:i64=0;
fn collectPaneCorner(id:i64,corner:i64,bone:i64,rigid:bool,glass:bool,p:Joint){
    var n=paneParts[..][id];if n<0{return;}
    if corner==0{paneCorner=0;paneJoint=bone;}
    if glass{
        if !rigid || bone!=paneJoint || paneCorner!=corner{paneParts[id]= -1;return;}
        paneCorner+=1;
        let first=id*8;var i:i64=0;
        while i<n && paneBones[..][first+i]!=bone{i+=1;}
        if i==8{paneParts[id]= -1;return;}
        let j=first+i;
        if i==n{paneBones[j]=bone;paneLocal[j]=PaneBound{lo:p,hi:p};paneParts[id]=n+1;}
        let b=paneLocal[..][j];
        let lo=joint(minf(p.x,b.lo.x),minf(p.y,b.lo.y),minf(p.z,b.lo.z));
        let hi=joint(maxf(p.x,b.hi.x),maxf(p.y,b.hi.y),maxf(p.z,b.hi.z));
        paneLocal[j]=PaneBound{lo:lo,hi:hi};
    }else if paneCorner!=0{paneParts[id]= -1;}
}
fn rigidPaneBounds(id:i64,bones:i64)->bool{
    let n=paneParts[..][id];
    if n<=0 || natureKind!=0 || boundCount<0 || boundCount+n>128 || boundRun%3!=0{return false;}
    var i:i64=0;while i<n{
        let j=id*8+i;let bone=paneBones[..][j];if bone>=bones{return false;}
        let b=paneLocal[..][j];let r=4+12*bone;
        var low:f64[3];var high:f64[3];var k:i64=0;
        while k<3{
            let q=r+k*4;let x=rows[..][q] as f64;let y=rows[..][q+1] as f64;let z=rows[..][q+2] as f64;
            let t=rows[..][q+3] as f64;
            low[k]=t+minf(x*b.lo.x,x*b.hi.x)+minf(y*b.lo.y,y*b.hi.y)+minf(z*b.lo.z,z*b.hi.z)-0.02;
            high[k]=t+maxf(x*b.lo.x,x*b.hi.x)+maxf(y*b.lo.y,y*b.hi.y)+maxf(z*b.lo.z,z*b.hi.z)+0.02;
            k+=1;
        }
        paneBounds[boundCount+i]=PaneBound{lo:joint(low[0],low[1],low[2]),hi:joint(high[0],high[1],high[2])};
        i+=1;
    }
    boundCount+=n;boundRun=0;boundNext= -1;panePoses+=1;return true;
}
