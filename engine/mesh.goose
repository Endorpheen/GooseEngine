// Reserve two dynamic slots after the immutable scene. Size against the Vulkan storage limit.
var sceneVertices:i64=2760000;var sceneBytes:i64=132480000;
var slotVertices:i64=1170000;var hitBytes:i64=29440000;
var singleScene:bool=false;
fn sizeScene(maxRange:i64){
    slotVertices=2340000;singleScene=true;
    if maxRange>=376320096{slotVertices=3710001;singleScene=false;}
    else if maxRange>=210240000{slotVertices=1980000;singleScene=false;}
    if herdSize>8{
        let requested=3710001+122001*(herdSize-8);
        if maxRange<(420000+2*requested)*48{puts(cs("Insufficient Vulkan storage range for this herd\0"));finish(218);}
        slotVertices=requested;singleScene=false;
    }
    sceneVertices=420000+2*slotVertices;if singleScene{sceneVertices=2760000;}sceneBytes=sceneVertices*48;hitBytes=sceneVertices/3*32;
}
extern fn vkCmdPushConstants(a:i64,b:i64,c:i64,d:i64,e:i64,f:i64);
var matrix:i64=0;
var eyeX:f64=0.0;
var eyeY:f64=2.1;
var eyeZ:f64=-7.4;
var yaw:f64=0.0;
var pitch:f64=0.0;
fn rowAt(index:i64,x:f64,y:f64,z:f64,offset:f64){
    viewAxes[index]=joint(x,y,z);
    let m=matrix+index*16;
    floatAt(m,x);floatAt(m+4,y);floatAt(m+8,z);
    floatAt(m+12,offset-x*eyeX-y*eyeY-z*eyeZ);
}
fn camera(){
    overlayStart= -1;
    areaActive=false;
    casterSkip=0;interiorPass=false;floatAt(matrix+108,0.0);
    floatAt(matrix+64,eyeX);floatAt(matrix+68,eyeY);floatAt(matrix+72,eyeZ);
    let c=cos(yaw);let s=sin(yaw);let u=sin(pitch);let v=cos(pitch);
    floatAt(matrix+112,v);floatAt(matrix+116,u);
    let scale=1.48;
    let horizontal=scale*(height as f64)/(width as f64);
    rowAt(0,c*horizontal,0.0,-s*horizontal,0.0);
    rowAt(1,s*u*scale,-v*scale,c*u*scale,0.0);
    rowAt(2,s*v,u,c*v,-0.055);
    rowAt(3,s*v,u,c*v,0.0);
    if tightPlanes{prepareCameraPlanes();}
}
var buffered:i64=0;
var staticCount:i64=0;
fn flushMesh(){
    if buffered==0{return;}
    if !bindingMesh && countV>staticCount && countV-staticCount>slotVertices{finish(11);}
    if vertexMap==0{buffered=0;return;}
    if (pendingDraw && countV-staticCount>slotVertices) || countV+dynamicBase>sceneVertices {finish(11);}
    if bindingMesh{
        if opaqueRanges && !mayTransmit[..][batchModel]{mayTransmit[batchModel]=transmittingMesh(data[..],buffered);}
        if plainPipe!=0{classifyBatch();}
        if countV>bindLimit{finish(181);}
        if clipSkin!=0{collectBoxes();}
        uploadVertices(skinMap+bindLimit*48+(countV-buffered)*16,bindWeights[..buffered*4]);
    }
    uploadVertices(vertexMap+(countV-buffered+dynamicBase)*48,data[..buffered*12]);
    buffered=0;
}
var red:f64=1.0;
var green:f64=1.0;
var blue:f64=1.0;
var surfaceMode:f64=0.0;
var grain:f64=0.0;
var density:f64=18.0;
fn material(r:f64,g:f64,b:f64,texture:f64){red=r;green=g;blue=b;grain=texture;}
var machinedProp:bool=false;
var exhibit:bool=false;var exX:f64=0.0;var exY:f64=0.0;var exZ:f64=0.0;var exC:f64=1.0;var exS:f64=0.0;
var silhouette:bool=false;
var sceneBend:f64=0.0;var sceneTime:f64=0.0;
var rollC:f64=1.0;var rollS:f64=0.0;
var viewRoll:f64=0.0;
var localMesh:bool=false;
var localX:f64=0.0;var localY:f64=0.0;var localZ:f64=0.0;
var syaw:f64=0.0;var cyaw:f64=1.0;var cpitch:f64=1.0;var spitch:f64=0.0;
var modelOn:bool=false;var originX:f64=0.0;var originZ:f64=0.0;var rotC:f64=1.0;var rotS:f64=0.0;
fn modelX(x:f64,z:f64)->f64{return originX+rotC*(x-originX)-rotS*(z-originZ);}
fn modelZ(x:f64,z:f64)->f64{return originZ+rotS*(x-originX)+rotC*(z-originZ);}
fn point(x:f64,y:f64,z:f64,u:f64,v:f64,light:f64){
    if buffered==4096{flushMesh();}
    let i=buffered*12;
    if bindingMesh{weightVertex(buffered*4,x,y,z,v);}
    data[i]=x as f32;data[i+1]=y as f32;data[i+2]=z as f32;data[i+3]=1.0;
    if sceneBend>0.0{
        let warped=scenePosition(x,y,z);
        data[i]=warped.x as f32;data[i+1]=warped.y as f32;
    }
    if exhibit{data[i]=(exX+(x*exC-(z-0.67)*exS)*1.48) as f32;data[i+1]=(exY+y*1.48) as f32;data[i+2]=(exZ+(x*exS+(z-0.67)*exC)*1.48) as f32;}
    if modelOn{data[i]=modelX(x,z) as f32;data[i+2]=modelZ(x,z) as f32;}
    if portalCPU{let p=transformed(transforms[..][bindingA],joint(x,y,z));data[i]=p.x as f32;data[i+1]=p.y as f32;data[i+2]=p.z as f32;}
    if localMesh{
        let lx=x*rollC-y*rollS+localX-z*0.16;let ly=y*rollC+x*rollS+localY+z*0.074;let lz=z+localZ;
        let horizontal=lz*cpitch-ly*spitch;
        data[i]=(eyeX+lx*cyaw+horizontal*syaw) as f32;
        data[i+1]=(eyeY+ly*cpitch+lz*spitch) as f32;
        data[i+2]=(eyeZ-lx*syaw+horizontal*cyaw) as f32;
    }
    data[i+4]=(red*light) as f32;data[i+5]=(green*light) as f32;data[i+6]=(blue*light) as f32;data[i+7]=1.0;
    if silhouette && red<2.6{data[i+4]=0.039;data[i+5]=0.027;data[i+6]=0.052;}
    data[i+8]=(u*density) as f32;data[i+9]=(v*density) as f32;data[i+10]=grain as f32;
    data[i+11]=surfaceMode as f32;
    if surfaceMode< -2.5 && !bindingMesh{
        includePane(countV+dynamicBase,1);
        if clearanceMode{paneVertex(countV,joint(data[..][i] as f64,data[..][i+1] as f64,data[..][i+2] as f64));}
    }
    if portalStyle>=0 && (surfaceMode==0.0 || surfaceMode==0.17){
        data[i+8]=(x+0.317*z) as f32;data[i+9]=(y+0.619*z) as f32;
        data[i+11]=(0.061+0.01*(portalStyle as f64)) as f32;
        if surfaceMode==0.17{data[i+11]=0.171;}
    }
    if machinedProp{data[i+8]=(x+0.317*z) as f32;data[i+9]=(y+0.619*z) as f32;data[i+11]=0.086;}
    if localMesh{data[i+11]= -2.0;data[i+8]=(x+z*0.52) as f32;data[i+9]=(y+z*0.87) as f32;}
    buffered+=1;countV+=1;
}
// Parametric quad defined by a corner and two edges.
fn face(x:f64,y:f64,z:f64,a:f64,b:f64,c:f64,d:f64,e:f64,f:f64,l:f64){
    let u=sqrt(a*a+b*b+c*c);let v=sqrt(d*d+e*e+f*f);
    point(x,y,z,0.0,0.0,l);point(x+a,y+b,z+c,u,0.0,l);point(x+d,y+e,z+f,0.0,v,l);
    point(x+d,y+e,z+f,0.0,v,l);point(x+a,y+b,z+c,u,0.0,l);point(x+a+d,y+b+e,z+c+f,u,v,l);
}
fn box(x:f64,y:f64,z:f64,w:f64,h:f64,d:f64){
    let a=x-w*0.5;let b=y-h*0.5;let c=z-d*0.5;
    face(a,b,c,w,0.0,0.0,0.0,h,0.0,0.83);
    face(a,b,c+d,w,0.0,0.0,0.0,h,0.0,0.66);
    face(a,b,c,0.0,0.0,d,0.0,h,0.0,0.57);
    face(a+w,b,c,0.0,0.0,d,0.0,h,0.0,0.72);
    face(a,b+h,c,w,0.0,0.0,0.0,0.0,d,1.0);
    face(a,b,c,w,0.0,0.0,0.0,0.0,d,0.38);
}
fn meshTriangle(x:f64,y:f64,z:f64,a:f64,b:f64,c:f64,d:f64,e:f64,f:f64){
    let nx=(b-y)*(f-z)-(c-z)*(e-y);
    let ny=(c-z)*(d-x)-(a-x)*(f-z);
    let nz=(a-x)*(e-y)-(b-y)*(d-x);
    let l=0.67+0.32*(nx*0.49+ny*0.78-nz*0.39)/sqrt(nx*nx+ny*ny+nz*nz+0.000000001);
    point(x,y,z,x,y,l);point(a,b,c,a,b,l);point(d,e,f,d,e,l);
}
// The CPU rigid path already knows the final transform. Write the final
// position and rotated unit normal together, without temporary attributes.
var rigidStream:bool=true;
fn rigidPoint(i:i64,x:f64,y:f64,z:f64,nx:f64,ny:f64,nz:f64){
    let m=transforms[..][bindingA];
    data[i]=(m.p.x+(m.u.x*x+m.v.x*y+m.w.x*z)) as f32;
    data[i+1]=(m.p.y+(m.u.y*x+m.v.y*y+m.w.y*z)) as f32;
    data[i+2]=(m.p.z+(m.u.z*x+m.v.z*y+m.w.z*z)) as f32;
    data[i+3]=1.0;
    data[i+4]=(red*0.86) as f32;data[i+5]=(green*0.86) as f32;data[i+6]=(blue*0.86) as f32;
    let a=m.u.x*nx+m.v.x*ny+m.w.x*nz;
    let b=m.u.y*nx+m.v.y*ny+m.w.y*nz;
    let c=m.u.z*nx+m.v.z*ny+m.w.z*nz;
    let k=1.0/maxf(0.00000001,sqrt(a*a+b*b+c*c));
    data[i+7]=(c*k) as f32;data[i+8]=(a*k) as f32;data[i+9]=(b*k) as f32;
    data[i+10]=grain as f32;data[i+11]= -1.0;
    buffered+=1;countV+=1;
}
// Store smooth normals in the spare alpha and UV lanes of untextured lofts.
fn curved(x:f64,y:f64,z:f64,nx:f64,ny:f64,nz:f64){
    if buffered==4096{flushMesh();}
    if portalCPU && rigidStream && !bindingMesh && !localMesh && !silhouette && surfaceMode>= -2.5{
        rigidPoint(buffered*12,x,y,z,nx,ny,nz);return;
    }
    let i=buffered*12;let inv=1.0/sqrt(nx*nx+ny*ny+nz*nz+0.000000001);
    point(x,y,z,0.0,0.0,0.86);
    data[i+7]=(nz*inv) as f32;data[i+8]=(nx*inv) as f32;data[i+9]=(ny*inv) as f32;data[i+11]= -1.0;
    if sceneBend>0.0{
        let n=sceneNormal(x,y,z,nx,ny,nz);
        data[i+7]=n.z as f32;data[i+8]=n.x as f32;data[i+9]=n.y as f32;
    }
    if exhibit{data[i+8]=((nx*exC-nz*exS)*inv) as f32;data[i+7]=((nx*exS+nz*exC)*inv) as f32;}
    if modelOn{data[i+8]=((nx*rotC-nz*rotS)*inv) as f32;data[i+7]=((nx*rotS+nz*rotC)*inv) as f32;}
    if portalCPU{let u=unitJoint(rotateBy(transforms[..][bindingA],joint(nx,ny,nz)));data[i+8]=u.x as f32;data[i+9]=u.y as f32;data[i+7]=u.z as f32;}
}
fn oval(x:f64,y:f64,z:f64,w:f64,h:f64,d:f64,lean:f64,taper:f64,n:i64){
    rigOval(data[..],-1,x,y,z,w,h,d,lean,taper,n);
}
fn ovalBands(n:i64)->i64{if n>=13{return 11;}return 5;}
fn rigOval(poseData:f32[:],id:i64,x:f64,y:f64,z:f64,w:f64,h:f64,d:f64,lean:f64,taper:f64,n:i64){
    var j:i64=0;
    let rings=ovalBands(n);
    while j<rings {
        let step=3.141592654/(rings as f64);let p=(j as f64)*step-1.570796327;let q=p+step;
        let cp=cos(p);let cq=cos(q);let s=sin(p);let t=sin(q);let r=cp*(1.0-s*taper);let k=cq*(1.0-t*taper);
        let low=y+h*s;let high=y+h*t;
        var i:i64=0;
        while i<n {
            let a=6.283185307*(i as f64)/(n as f64);let b=6.283185307*((i+1) as f64)/(n as f64);
            let u=w*cos(a);let v=d*sin(a);let g=w*cos(b);let f=d*sin(b);
            let ax=x+r*u+lean*s;let az=z+r*v;let bx=x+r*g+lean*s;let bz=z+r*f;
            let cx=x+k*u+lean*t;let cz=z+k*v;let dx=x+k*g+lean*t;let dz=z+k*f;
            let nx=u/(w*w);let nz=v/(d*d);let mx=g/(w*w);let mz=f/(d*d);
            let bottom=s*(1.0-s*taper)+taper*cp*cp;let top=t*(1.0-t*taper)+taper*cq*cq;
            let ay=(bottom-lean*nx*cp)/h;let by=(bottom-lean*mx*cp)/h;
            let cy=(top-lean*nx*cq)/h;let dy=(top-lean*mx*cq)/h;
            if reuseCorners && id>=0{
                if i>0{copyPoseVertex(poseData,id,3);copyPoseVertex(poseData,id,2);}
                else{smoothVertex(poseData,id,ax,low,az,nx*cp,ay,nz*cp);smoothVertex(poseData,id,cx,high,cz,nx*cq,cy,nz*cq);}
                smoothVertex(poseData,id,bx,low,bz,mx*cp,by,mz*cp);
                copyPoseVertex(poseData,id,1);copyPoseVertex(poseData,id,3);
                smoothVertex(poseData,id,dx,high,dz,mx*cq,dy,mz*cq);
                i+=1;continue;
            }
            smoothVertex(poseData,id,ax,low,az,nx*cp,ay,nz*cp);smoothVertex(poseData,id,cx,high,cz,nx*cq,cy,nz*cq);smoothVertex(poseData,id,bx,low,bz,mx*cp,by,mz*cp);
            smoothVertex(poseData,id,bx,low,bz,mx*cp,by,mz*cp);smoothVertex(poseData,id,cx,high,cz,nx*cq,cy,nz*cq);smoothVertex(poseData,id,dx,high,dz,mx*cq,dy,mz*cq);
            i+=1;
        }
        j+=1;
    }
}
// Ring extrusion along the local forward axis.
// Turned view-space parts retain local texture coordinates. Interpolate
// unwrapped azimuth and cone slope separately from the flat end faces.
fn turnedPoint(x:f64,y:f64,z:f64,a:f64,slope:f64,arc:f64){
    if machinedProp{
        curved(x,y,z,cos(a),sin(a),slope);
        if smoothVanes{
            let index=(buffered-1)*12;data[index+3]=loftUV(z-0.67,arc-0.59) as f32;data[index+11]=0.086;
        }
        return;
    }
    point(x,y,z,0.0,0.0,0.91);
    let k=(buffered-1)*12;
    data[k+7]=slope as f32;
    data[k+8]=z as f32;data[k+9]=arc as f32;
    data[k+11]=(-2.12-0.032*(a+viewRoll)) as f32;
}
fn sleeve(x:f64,y:f64,z:f64,r:f64,endRadius:f64,length:f64,n:i64){
    var steps=n;
    if (localMesh || machinedProp) && n>=12 && n<32{steps=32;}
    let turned=(localMesh || machinedProp) && n>=12 && length>0.0;
    var slope:f64=0.0;if turned{slope=(r-endRadius)/length;}
    var i:i64=0;
    while i<steps{
        let a=((i as f64)+0.5)*6.283185307/(steps as f64);
        let b=a+6.283185307/(steps as f64);
        let s=sin(a);let c=cos(a);let u=sin(b);let v=cos(b);
        if turned{
            // Unwrap by arc length with the texture cut under the barrel.
            // Keep the last triangle on the same side of the cut.
            let sector=(i+steps/4)%steps;
            let stride=(r+endRadius)*3.141592654/(steps as f64);
            let left=(sector as f64)*stride;let right=left+stride;
            if r>0.0{
                turnedPoint(x+r*c,y+r*s,z,a,slope,left);
                turnedPoint(x+endRadius*c,y+endRadius*s,z+length,a,slope,left);
                turnedPoint(x+r*v,y+r*u,z,b,slope,right);
            }
            if endRadius>0.0{
                turnedPoint(x+r*v,y+r*u,z,b,slope,right);
                turnedPoint(x+endRadius*c,y+endRadius*s,z+length,a,slope,left);
                turnedPoint(x+endRadius*v,y+endRadius*u,z+length,b,slope,right);
            }
        }else{
            if (!localMesh && !machinedProp) || r>0.0{meshTriangle(x+r*c,y+r*s,z,x+endRadius*c,y+endRadius*s,z+length,x+r*v,y+r*u,z);}
            if (!localMesh && !machinedProp) || endRadius>0.0{meshTriangle(x+r*v,y+r*u,z,x+endRadius*c,y+endRadius*s,z+length,x+endRadius*v,y+endRadius*u,z+length);}
        }
        i+=1;
    }
}
fn setEmitter(x:f64,y:f64,z:f64,power:f64){
    lampCenter=joint(x,y,z);
    floatAt(matrix+80,x);floatAt(matrix+84,y);floatAt(matrix+88,z);floatAt(matrix+92,power);
}
// The source stays in Goose storage. Only the mapped Vulkan destination
// belongs to the driver. The source pointer is borrowed for this call.
fn uploadVertices(destination:i64,source:const f32[:]){
    if source.len==0{return;}
    memcpy(destination,unsafe_c_bits(unsafe_c_slice_data<c_ptr<const f32>>(source)) as i64,source.len*4);
}
fn scenePosition(x:f64,y:f64,z:f64)->Joint{
    let dx=sceneBend*(0.62*sin(y*1.9+z+sceneTime*1.5)+0.088*z);
    let dy=sceneBend*0.52*sin(x*1.2+z*0.7+sceneTime*1.9);
    return joint(x+dx,y+dy,z);
}
// Inverse transpose of the displacement Jacobian. The normal stays
// perpendicular to both warped tangent directions.
fn sceneNormal(x:f64,y:f64,z:f64,nx:f64,ny:f64,nz:f64)->Joint{
    let p=sceneBend*0.62*cos(y*1.9+z+sceneTime*1.5);
    let q=sceneBend*0.52*cos(x*1.2+z*0.7+sceneTime*1.9);
    let a=1.9*p;let b=p+0.088*sceneBend;let c=1.2*q;let d=0.7*q;
    let det=1.0-a*c;
    return unitJoint(joint(nx-c*ny,ny-a*nx,nz*det-b*(nx-c*ny)-d*(ny-a*nx)));
}
