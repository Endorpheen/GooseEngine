// Each joint encloses all bind positions that it can influence. A linear
// blend remains inside the union's bounding box after the pose transforms.
struct PoseBox {center:Joint,extent:Joint}
var restBoxes:f32[6144];var boxStart:i64[37];var boxCount:i64[37];
var boxCursor:i64=0;var boxModel:i64=0;
var posedBoxes:f32[4608];
var clipSkin:i64=0;
var shadowSkipped:i64=0;var cameraSkipped:i64=0;
fn beginBoxes(id:i64){
    if restUsed==0{boxCursor=0;}
    boxModel=id;boxStart[id]=boxCursor;boxCount[id]=0;
}
fn includeBindPoint(bone:i64,p:i64){
    let start=boxStart[..][boxModel];
    if start+bone>=1024{return;}
    while boxCursor<=start+bone{
        var k:i64=0;while k<3{
            restBoxes[boxCursor*6+k]=1000000.0;restBoxes[boxCursor*6+k+3]= -1000000.0;k+=1;
        }
        boxCursor+=1;
    }
    let i=(start+bone)*6;var k:i64=0;
    while k<3{
        let v=data[..][p+k];
        if v<restBoxes[..][i+k]{restBoxes[i+k]=v;}
        if v>restBoxes[..][i+k+3]{restBoxes[i+k+3]=v;}
        k+=1;
    }
}
fn collectBoxes(){
    var i:i64=0;while i<buffered{
        let a=(bindWeights[..][4*i] as i64)/3;
        let b=(bindWeights[..][4*i+1] as i64)/3;
        if paneRig{
            let k=i*12;let glass=transmittingVertex(data[..],k);
            let rigid=a==b && bindWeights[..][4*i+3]==0.0;
            collectPaneCorner(boxModel,(countV-buffered+i)%3,a,rigid,glass,joint(data[..][k] as f64,data[..][k+1] as f64,data[..][k+2] as f64));
        }
        includeBindPoint(a,i*12);
        if a!=b{includeBindPoint(b,i*12);}
        i+=1;
    }
}
fn finishBoxes(id:i64){
    let start=boxStart[..][id];boxCount[id]=boxCursor-start;
    var i=start*6;while i<boxCursor*6{
        if restBoxes[..][i]<=restBoxes[..][i+3]{
            var k:i64=0;while k<3{
                let lo=restBoxes[..][i+k] as f64;let hi=restBoxes[..][i+k+3] as f64;
                restBoxes[i+k]=((lo+hi)*0.5) as f32;restBoxes[i+k+3]=((hi-lo)*0.5) as f32;k+=1;
            }
        }
        i+=6;
    }
}
fn poseBox(id:i64,bones:i64,index:i64){
    let p=index*6;posedBoxes[p+3]= -1.0;
    if natureKind==6 || boxStart[..][id]+bones>1024 || boxCount[..][id]>bones{return;}
    if natureKind==1 && (!clipGround || bones!=17){return;}
    if natureKind==5 && (!clipGround || terrainEnd==0){return;}
    var lo:f64[3];var hi:f64[3];var k:i64=0;
    while k<3{lo[k]=1000000.0;hi[k]= -1000000.0;k+=1;}
    var i:i64=0;while i<boxCount[..][id]{
        let q=(boxStart[..][id]+i)*6;let j=4+12*i;i+=1;
        if restBoxes[..][q+3]<0.0{continue;}
        let x=restBoxes[..][q] as f64;let y=restBoxes[..][q+1] as f64;let z=restBoxes[..][q+2] as f64;
        let w=restBoxes[..][q+3] as f64;let h=restBoxes[..][q+4] as f64;let d=restBoxes[..][q+5] as f64;
        k=0;while k<3{
            let r=j+4*k;let a=rows[..][r] as f64;let b=rows[..][r+1] as f64;let c=rows[..][r+2] as f64;
            let center=a*x+b*y+c*z+(rows[..][r+3] as f64);
            let half=absf(a)*w+absf(b)*h+absf(c)*d;
            lo[k]=minf(lo[k],center-half);hi[k]=maxf(hi[k],center+half);k+=1;
        }
    }
    if hi[0]<lo[0]{return;}
    if natureKind==1{
        lo[1]= -groundAmplitude()-tileDepression;hi[1]=groundAmplitude();
    }else if natureKind==5{
        lo[1]-=groundAmplitude()+deepestTrack;hi[1]+=groundAmplitude();
    }
    var margin=0.02;
    if natureKind==4{let f=absf(rows[..][2] as f64);margin+=0.027*f+0.012*f*f;}
    k=0;while k<3{
        posedBoxes[p+k]=((lo[k]+hi[k])*0.5) as f32;
        posedBoxes[p+k+3]=((hi[k]-lo[k])*0.5+margin) as f32;k+=1;
    }
}
var viewAxes:Joint[4];var sunAxes:Joint[4];var sunOffsets:f64[4];
fn projectedRadius(axis:Joint,extent:Joint)->f64{
    return absf(axis.x)*extent.x+absf(axis.y)*extent.y+absf(axis.z)*extent.z;
}
fn outsideView(box:PoseBox,solar:bool)->bool{
    if box.extent.x<0.0{return false;}
    if solar{
        var containsCenter=true;
        var i:i64=0;while i<3{
            let axis=sunAxes[..][i];let c=jdot(axis,box.center)+sunOffsets[..][i];
            if c>1.0 || c< -1.0 || (i==2 && c<0.0){containsCenter=false;}
            let r=projectedRadius(axis,box.extent)+0.0001;
            if c>1.0+r || (i==2 && c< -r) || c< -1.0-r{return true;}
            i+=1;
        }
        if tightPlanes && !containsCenter{return separatedCaster(box);}
        return false;
    }
    let relative=joint(box.center.x-eyeX,box.center.y-eyeY,box.center.z-eyeZ);
    let forward=viewAxes[..][3];let far=jdot(forward,relative)+projectedRadius(forward,box.extent)+0.001;
    if far<0.0{return true;}
    if tightPlanes{return outsideCameraSides(relative,box.extent);}
    var i:i64=0;while i<2{
        let axis=viewAxes[..][i];
        if absf(jdot(axis,relative))>far+projectedRadius(axis,box.extent){return true;}
        i+=1;
    }
    return false;
}
fn hiddenJob(i:i64,solar:bool)->bool{
    let p=i*6;let v=posedBoxes[..];
    let center=joint(v[p] as f64,v[p+1] as f64,v[p+2] as f64);
    let extent=joint(v[p+3] as f64,v[p+4] as f64,v[p+5] as f64);
    return outsideView(PoseBox{center:center,extent:extent},solar);
}
// Emit contiguous ranges in their original order, including all unbound gaps.
fn drawPosed(first:i64,end:i64,solar:bool,materials:bool){
    var full=framePipeline();var simple=plainPipe;var fibers=vanePipe;
    if materials && areaActive && areaPipe!=0{full=areaPipe;simple=areaPlain;fibers=areaVane;}
    var start=first+dynamicBase;let limit=end+dynamicBase;
    let clip=(solar && (clipSkin&1)!=0) || (!solar && (clipSkin&2)!=0);
    var current=full;var cursorV=start;
    if clip || materials{
        var i:i64=0;while i<jobCount{
            let job=skinJobs[..][i];i+=1;
            if job.output<cursorV || job.output+job.count>limit{continue;}
            if current!=full && job.output>cursorV{
                if cursorV>start{vkCmdDraw(commands,cursorV-start,1,start,0);}
                start=cursorV;current=full;vkCmdBindPipeline(commands,0,full);
            }
            cursorV=job.output+job.count;
            var hidden=false;
            if clip{
                if tightPlanes && !solar{hidden=cameraHidden[..][i-1];}else{hidden=hiddenJob(i-1,solar);}
            }
            if hidden{
                if job.output>start{vkCmdDraw(commands,job.output-start,1,start,0);}
                start=cursorV;
                if solar{shadowSkipped+=job.count;}else{cameraSkipped+=job.count;}
                continue;
            }
            var next=full;
            if materials && jobPlain[..][i-1]{next=simple;plainVertices+=job.count;}
            if materials && jobVane[..][i-1]{next=fibers;vaneVertices+=job.count;}
            if next!=current{
                if job.output>start{vkCmdDraw(commands,job.output-start,1,start,0);}
                start=job.output;current=next;
                vkCmdBindPipeline(commands,0,current);
            }
        }
    }
    if current!=full{
        if cursorV>start{vkCmdDraw(commands,cursorV-start,1,start,0);}
        start=cursorV;vkCmdBindPipeline(commands,0,full);
    }
    if limit>start{vkCmdDraw(commands,limit-start,1,start,0);}
}

// In homogeneous clip space the side planes are W +/- X and W +/- Y.
// Project each box onto the combined plane, keeping cancellation between axes.
var tightPlanes:bool=false;
var cameraPlanes:Joint[4];
fn prepareCameraPlanes(){
    var i:i64=0;while i<2{
        let forward=viewAxes[..][3];let row=viewAxes[..][i];
        cameraPlanes[2*i]=offsetJoint(forward,row,1.0);
        cameraPlanes[2*i+1]=offsetJoint(forward,row,-1.0);
        i+=1;
    }
}
fn outsideCameraSides(relative:Joint,extent:Joint)->bool{
    var i:i64=0;while i<4{
        let plane=cameraPlanes[..][i];
        if jdot(plane,relative)+projectedRadius(plane,extent)< -0.001{return true;}
        i+=1;
    }
    return false;
}

// The existing three light-space slabs test the faces of the shadow volume.
// Complete the box separation test with world axes and edge cross products.
// The light transform is orthogonal with X,Y in [-1,1] and Z in [0,1].
var lightCenter:Joint;var extraAxes:Joint[12];var extraRadii:f64[12];var extraCount:i64=0;
fn prepareLightAxes(){
    extraCount=0;lightCenter=joint(0.0,0.0,0.0);
    var edges:Joint[3];var i:i64=0;
    while i<3{
        let row=sunAxes[..][i];let norm2=jdot(row,row);if norm2<0.000000000001{return;}
        let inverse=offsetJoint(joint(0.0,0.0,0.0),row,1.0/norm2);
        var middle=0.0;var half=1.0;if i==2{middle=0.5;half=0.5;}
        lightCenter=offsetJoint(lightCenter,inverse,middle-sunOffsets[..][i]);
        edges[i]=offsetJoint(joint(0.0,0.0,0.0),inverse,half);i+=1;
    }
    i=0;while i<12{
        var axis=joint(1.0,0.0,0.0);
        if i%3==1{axis=joint(0.0,1.0,0.0);}if i%3==2{axis=joint(0.0,0.0,1.0);}
        if i>=3{axis=jcross(axis,edges[i/3-1]);}
        i+=1;if jdot(axis,axis)<0.00000001{continue;}
        axis=unitJoint(axis);
        extraAxes[extraCount]=axis;
        extraRadii[extraCount]=absf(jdot(axis,edges[0]))+absf(jdot(axis,edges[1]))+absf(jdot(axis,edges[2]))+0.01;
        extraCount+=1;
    }
}
fn separatedCaster(box:PoseBox)->bool{
    let relative=vectorTo(lightCenter,box.center);
    var i:i64=0;while i<extraCount{
        let axis=extraAxes[..][i];
        if absf(jdot(axis,relative))>extraRadii[..][i]+projectedRadius(axis,box.extent){return true;}
        i+=1;
    }
    return false;
}

// Both opaque passes consume the same camera and the same completed pose
// bounds. Compute this mask before waiting for the preceding GPU submission.
var cameraHidden:bool[768];
fn prepareCameraMask(){
    if !tightPlanes || (clipSkin&2)==0{return;}
    var i:i64=0;while i<jobCount{
        cameraHidden[i]=hiddenJob(i,false);i+=1;
    }
}
