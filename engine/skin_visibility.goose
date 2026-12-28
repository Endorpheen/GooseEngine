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
        var i:i64=0;while i<3{
            let axis=sunAxes[..][i];let c=jdot(axis,box.center)+sunOffsets[..][i];
            let r=projectedRadius(axis,box.extent)+0.0001;
            if c>1.0+r || (i==2 && c< -r) || c< -1.0-r{return true;}
            i+=1;
        }
        return false;
    }
    let relative=joint(box.center.x-eyeX,box.center.y-eyeY,box.center.z-eyeZ);
    let forward=viewAxes[..][3];let far=jdot(forward,relative)+projectedRadius(forward,box.extent)+0.001;
    if far<0.0{return true;}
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
            if clip && hiddenJob(i-1,solar){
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
