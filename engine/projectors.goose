// Projectors use downward perspective, a fixed optical center and a moving
// cone axis. Two wide beams have dedicated maps. Local beams occupy a 16x16
// depth atlas. Optical slopes and projected patterns use the same coordinates.
extern fn vkCmdSetViewport(cmd:i64,first:i32,count:i32,vp:i64);
extern fn vkCmdSetScissor(cmd:i64,first:i32,count:i32,rect:i64);
const areaBase:i64=4072;const lightWords:i64=4096;
var lightCount:i64=0;var lightRecords:f32[4096];var lightGrid:bool=false;
var lightingBuffer:i64=0;var lightingMap:i64=0;var stageViewport:i64=0;
var lastShow:bool=false;
fn placeProjector(i:i64,p:Joint,d:Joint,c:Joint,width:f64,power:f64,kind:i64,angle:f64){
    let j=i*12+4;
    lightRecords[j]=p.x as f32;lightRecords[j+1]=p.y as f32;lightRecords[j+2]=p.z as f32;lightRecords[j+3]=power as f32;
    lightRecords[j+4]=d.x as f32;lightRecords[j+5]=d.z as f32;lightRecords[j+6]=width as f32;lightRecords[j+7]=kind as f32;
    lightRecords[j+8]=c.x as f32;lightRecords[j+9]=c.y as f32;lightRecords[j+10]=c.z as f32;lightRecords[j+11]=angle as f32;
}
fn projectValue(i:i64,k:i64)->f64{return lightRecords[..][4+i*12+k] as f64;}
fn fixtures(){
    var i:i64=0;while i<258{
        if projectValue(i,3)>0.0{
            let x=projectValue(i,0);let y=projectValue(i,1);let z=projectValue(i,2);
            let dx=projectValue(i,4);let dz=projectValue(i,5);
            material(0.157,0.127,0.12,0.41);tube(x,y+0.38,z,x+dx*0.09,y-0.09,z+dz*0.09,0.114,7);
            material(1.71+projectValue(i,8),projectValue(i,9)*2.34,projectValue(i,10)*2.81,0.0);
            tube(x+dx*0.09,y-0.09,z+dz*0.09,x+dx*0.15,y-0.15,z+dz*0.15,0.094,7);
        }
        i+=1;
    }
}
fn beamVolumes(){
    if lightCount==0 || !shadowed() || settings[6]==0{return;}
    surfaceMode=4.0;density=1.0;
    var i:i64=0;while i<258{
        if projectValue(i,3)>0.0{
            let h=projectValue(i,1);let w=h*projectValue(i,6);
            let dx=projectValue(i,4)*h;let dz=projectValue(i,5)*h;
            let x=projectValue(i,0)+dx*0.5;let z=projectValue(i,2)+dz*0.5;
            let r=absf(dx)*0.5+w;let s=absf(dz)*0.5+w;
            let index=i as f64;material(index,0.0,0.0,0.0);
            volumeBox(joint(x-r,0.0,z-s),joint(x+r,h,z+s),index,0.0);
        }
        i+=1;
    }
    surfaceMode=0.0;density=18.0;
}
fn setLightViewport(x:i64,y:i64,side:i64){
    let p=stageViewport;floatAt(p,x as f64);floatAt(p+4,y as f64);floatAt(p+8,side as f64);floatAt(p+12,side as f64);
    floatAt(p+20,1.0);put(p+24,x);put(p+28,y);put(p+32,side);put(p+36,side);
    vkCmdSetViewport(commands,0,1,addr(p));vkCmdSetScissor(commands,0,1,addr(p+24));
}
fn projectorMatrix(i:i64){
    let x=projectValue(i,0);let y=projectValue(i,1);let z=projectValue(i,2);
    var f:f64=2.49;if i>=256{f=0.699;}
    clearRecord(lightMatrix,64);
    floatAt(lightMatrix,f);floatAt(lightMatrix+12,-f*x);
    floatAt(lightMatrix+24,f);floatAt(lightMatrix+28,-f*z);
    floatAt(lightMatrix+36,-1.0);floatAt(lightMatrix+44,y-0.31);
    floatAt(lightMatrix+52,-1.0);floatAt(lightMatrix+60,y);
}
fn renderProjectors()->bool{
    lightRecords[0]=lightCount as f32;
    lightRecords[1]=0.0;lightRecords[2]=0.0;lightRecords[3]=0.0;
    if eyeZ>60.0{lightRecords[1]=(storm*snowDepth) as f32;lightRecords[2]=maxf(rainRate*0.76,soilMoisture) as f32;lightRecords[3]=lightning as f32;}
    var size:i64=8;if lightCount>0{size=3100;if lightGrid{buildLightGrid();size=areaBase;}}else{lightRecords[4]=impactTime as f32;lightRecords[5]=rainRate as f32;}
    if wallTest && lightCount==0{selectLampWall();size=16;}
    uploadVertices(lightingMap,lightRecords[..size]);
    if areaActive{
        var radius=0.0;
        if clearanceMode{
            radius=4096.0;var node:i64=0;while node<4{
                let k=areaBase+4*node;let v=lightRecords[..];
                let p=joint(v[k] as f64,v[k+1] as f64,v[k+2] as f64);
                radius=minf(radius,lampClearance(p));node+=1;
            }
        }
        lightRecords[areaBase+19]=(1.0+radius) as f32;
        uploadVertices(lightingMap+areaBase*4,lightRecords[areaBase..]);
    }
    if lightCount==0{
        if lastShow{
            clearRecord(lightMatrix,64);floatAt(lightMatrix+36,-0.0625);floatAt(lightMatrix+44,0.875);floatAt(lightMatrix+60,1.0);
            lastShow=false;staticReady=false;
        }
        return false;
    }
    lastShow=true;lastSky=false;skyInitialized=true;
    var i:i64=0;while i<2{
        wide(lightInfo+24,sunFrame[i]);projectorMatrix(256+i);beginLight(lightInfo);
        vkCmdDraw(commands,casterEnd-3,1,3,0);
        vkCmdDraw(commands,movingEnd-staticCount,1,staticCount+dynamicBase,0);
        vkCmdEndRenderPass(commands);i+=1;
    }
    wide(lightInfo+24,sunFrame[2]);beginLight(lightInfo);
    let tile=lightSize/16;i=0;while i<256{
        if projectValue(i,3)>0.0{
            let x=projectValue(i,0);let z=projectValue(i,2);
            projectorMatrix(i);setLightViewport((i%16)*tile,(i/16)*tile,tile);
            vkCmdPushConstants(commands,lightLayout,17,0,128,addr(lightMatrix));
            var j:i64=0;while j<jobCount{
                let b=skinBounds[..][j];
                if absf(x-b.x)<b.y+3.26 && absf(z-b.z)<b.y+3.26{
                    let job=skinJobs[..][j];vkCmdDraw(commands,job.count,1,job.output,0);
                }
                j+=1;
            }
        }
        i+=1;
    }
    vkCmdEndRenderPass(commands);wide(lightInfo+24,lightFrame);return true;
}
fn projectorDecoration(){
    op(4,71);word(3171);word(6);word(16);
    op(3,71);word(3172);word(2);op(5,72);word(3172);word(0);word(35);word(0);
    op(4,71);word(3174);word(34);word(0);op(4,71);word(3174);word(33);word(3);
}
fn projectorTypes(){
    op(4,43);word(42);word(3170);word(lightWords/4);
    op(4,28);word(3171);word(4);word(3170);
    op(3,30);word(3172);word(3171);
    op(4,32);word(3173);word(2);word(3172);
    op(4,59);word(3173);word(3174);word(2);
    op(4,32);word(3175);word(2);word(4);
}
fn lightRow(i:i64)->i64{
    let p=fresh();op(6,65);word(3175);word(p);word(3174);word(43);word(i);
    let id=fresh();load4(id,p);return id;
}
fn coneMask(a:i64,b:i64,r2:i64,kind:i64,phase:i64)->i64{
    let fall=sq(sat(inv(r2)));
    let u=subf(mulf(a,ext(14,phase)),mulf(b,ext(13,phase)));
    let v=plus(mulf(a,ext(13,phase)),mulf(b,ext(14,phase)));
    let petals=ext(13,plus(scale(u,11.0),scale(ext(14,scale(v,9.0)),2.73)));
    let blades=plus(lit(0.06),scale(sat(scale(petals,4.0)),0.94));
    let rings=plus(lit(0.26),scale(sq(ext(13,plus(scale(r2,12.0),phase))),0.74));
    return mulf(fall,branchValue(branchValue(blades,rings,above(kind,2.5)),lit(1.0),above(kind,1.5)));
}
fn projectorShadow(source:i64,index:i64,d:Ray)->i64{
    let h=ext2(40,lit(0.31),d.y);var factor:f64=0.3495;if source==2{factor=1.245;}
    let u=plus(lit(0.5),scale(divf(d.x,h),-factor));let v=plus(lit(0.5),scale(divf(d.z,h),-factor));
    let ref=subf(lit(0.99961),divf(lit(0.31),h));
    if source==2{
        let col=ext(10,scale(index,0.0625));let row=scale(ext(8,scale(index,0.0625)),0.0625);
        return solarTap(2,plus(col,scale(sat(u),0.0625)),plus(row,scale(sat(v),0.0625)),ref);
    }
    let r=0.00034;
    return scale(plus(plus(solarTap(source,plus(u,lit(r)),v,ref),solarTap(source,subf(u,lit(r)),v,ref)),plus(solarTap(source,u,plus(v,lit(r)),ref),solarTap(source,u,subf(v,lit(r)),ref))),0.25);
}
fn oneProjector(source:i64,id:i64,p:Ray,n:Ray,eye:Ray,rough:i64,base:Ray)->Ray{
    let addr0=asIndex(plus(scale(id,3.0),lit(1.0)));
    let a=lightRow(addr0);let b=lightRow(integerOp(128,addr0,44));
    let d=diff3(unpackRay(a),p);let h=ext2(40,lit(0.01),d.y);let width=component(b,2);
    let u=divf(plus(divf(d.x,h),component(b,0)),width);let v=divf(plus(divf(d.z,h),component(b,1)),width);
    // The mask and near fade vanish outside this support. Reject before
    // fetching the pattern record or evaluating its trigonometric terms.
    let r2=plus(sq(u),sq(v));
    let support=ext2(37,inv(r2),ext2(37,component(a,3),subf(d.y,lit(0.31))));
    let end=fresh();let skip=fresh();pathBranch(above(support,0.0),end,skip);
    let c=lightRow(integerOp(128,addr0,45));
    let cone=coneMask(u,v,r2,component(b,3),component(c,3));
    let weight=mulf(mulf(component(a,3),cone),sat(scale(subf(d.y,lit(0.31)),2.4)));
    let l=norm(d);let litSide=sat(dp(n,l));
    let power=divf(lit(2.0),plus(sq(sq(rough)),lit(0.001)));
    let edge=ext2(26,sat(dp(n,norm(sum3(eye,l)))),power);
    let spec=scale(mulf(edge,power),0.0074);
    let light=sum3(base,gray(spec));
    let irradiance=mulf(mulf(litSide,weight),mulf(projectorShadow(source,id,d),falloff(scale(dp(d,d),0.009))));
    let value=times3(product(light,unpackRay(c)),irradiance);
    return pathMerge(value,gray(lit(0.0)),end,skip);
}
// Each local optical axis travels at most 0.19 times its height. With the
// maximum cone radius and fixture travel, a 3x3 cell window covers every hit.
fn stageLighting(p:Ray,n:Ray,view:Ray,rough:i64,enabled:i64)->Ray{
    let end=fresh();let skip=fresh();pathBranch(enabled,end,skip);
    let src=unpackRay(21);let base=product(src,src);
    let wide=sum3(oneProjector(0,lit(256.0),p,n,view,rough,base),oneProjector(1,lit(257.0),p,n,view,rough,base));
    let originX=ext(8,scale(subf(p.x,lit(44.0)),0.4));let originZ=ext(8,scale(plus(p.z,lit(61.0)),0.4));
    let candidates=projectorCandidates(originX,originZ,p.y);
    let first=packRay(wide);let start=fresh();let head=fresh();let body=fresh();let tail=fresh();let done=fresh();
    let value=fresh();let mask=fresh();let nextValue=fresh();let nextMask=fresh();
    op(2,249);word(start);op(2,248);word(start);op(2,249);word(head);op(2,248);word(head);
    op(7,245);word(4);word(value);word(first);word(start);word(nextValue);word(tail);
    op(7,245);word(42);word(mask);word(candidates);word(start);word(nextMask);word(tail);
    let more=fresh();op(5,171);word(17);word(more);word(mask);word(43);
    op(4,246);word(done);word(tail);word(2);op(4,250);word(more);word(body);word(done);op(2,248);word(body);
    let bit=fresh();op(6,12);word(42);word(bit);word(9);word(73);word(mask);
    let index=asFloat(bit);
    let row=ext(8,scale(index,0.33333334));
    let x=subf(plus(originX,subf(index,scale(row,3.0))),lit(1.0));let z=subf(plus(originZ,row),lit(1.0));
    let bound=ext2(40,ext(4,subf(x,lit(7.5))),ext(4,subf(z,lit(7.5))));
    let id=ext2(37,lit(255.0),ext2(40,lit(0.0),plus(x,scale(z,16.0))));
    let light=oneProjector(2,id,p,n,view,rough,base);
    let sum=packRay(sum3(unpackRay(value),chooseRay(above(bound,7.5),gray(lit(0.0)),light)));
    op(2,249);word(tail);op(2,248);word(tail);
    op(4,83);word(4);word(nextValue);word(sum);
    let rest=integerOp(130,mask,44);op(5,199);word(42);word(nextMask);word(mask);word(rest);
    op(2,249);word(head);op(2,248);word(done);
    return pathMerge(unpackRay(value),gray(lit(0.0)),end,skip);
}
fn beamTaps(source:i64,id:i64,center:Ray,a:Ray,b:Ray)->i64{
    let samples=Ray{x:projectorShadow(source,id,center),y:projectorShadow(source,id,a),z:projectorShadow(source,id,b)};
    return packRay(samples);
}
// The flat fixture ID is constant across the proxy. Select its map before
// the three chord samples so no discarded map contributes texture reads.
fn beamVisibility(id:i64,center:Ray,a:Ray,b:Ray)->Ray{
    let done=fresh();let local=fresh();pathBranch(above(id,255.5),done,local);
    let join=fresh();let left=fresh();let right=fresh();
    let second=above(id,256.5);
    op(3,247);word(join);word(0);op(4,250);word(second);word(right);word(left);
    op(2,248);word(right);let r=beamTaps(1,id,center,a,b);op(2,249);word(join);
    op(2,248);word(left);let l=beamTaps(0,id,center,a,b);op(2,249);word(join);
    op(2,248);word(join);let wide=mergeRGB(r,l,right,left);op(2,249);word(done);
    op(2,248);word(local);let tile=beamTaps(2,id,center,a,b);op(2,249);word(done);
    op(2,248);word(done);return unpackRay(mergeRGB(wide,tile,join,local));
}
// Analytic closest approach of the viewing ray and the beam axis. Integrate
// a radial extinction profile along that chord and reject occluded shafts.
fn beamColor()->i64{
    let id=ext(8,plus(component(21,0),lit(0.5)));let q=asIndex(plus(scale(id,3.0),lit(1.0)));
    let a=lightRow(q);let b=lightRow(integerOp(128,q,44));let c=lightRow(integerOp(128,q,45));
    let eye=unpackRay(pushRow(4));let entry=diff3(unpackRay(23),eye);
    let v=norm(entry);let delta=diff3(eye,unpackRay(a));
    let axis=norm(Ray{x:component(b,0),y:lit(-1.0),z:component(b,1)});
    let cosA=dp(v,axis);let sin2=ext2(40,lit(0.001),inv(sq(cosA)));
    let where=divf(subf(dp(delta,axis),mulf(cosA,dp(delta,v))),sin2);
    let at=subf(mulf(where,cosA),dp(delta,v));
    let d=sum3(delta,times3(v,at));let e=diff3(d,times3(axis,where));
    let width=component(b,2);let radius=ext2(40,lit(0.003),mulf(where,width));
    let transverse=divf(dp(e,e),sq(radius));
    let fade=mulf(sat(scale(at,2.0)),mulf(sat(where),sat(scale(plus(component(a,1),d.y),2.0))));
    let profile=mulf(ext(27,scale(transverse,-2.62)),ease(sat(scale(inv(transverse),1.53))));
    let chord=mulf(radius,ext(32,sin2));
    let half=mulf(chord,ext(31,sat(inv(transverse))));
    let near=ext(31,dp(entry,entry));
    let start=ext2(40,near,subf(at,half));
    let stop=ext2(37,mulf(near,volumeRatio),plus(at,half));
    let span=ext2(40,lit(0.0),subf(stop,start));
    let fog=branchValue(mulf(fade,profile),lit(0.0),above(span,0.0));
    let end=fresh();let miss=fresh();pathBranch(above(fog,0.0001),end,miss);
    op(4,61);word(53);word(56);word(55);op(4,61);word(53);word(3163);word(3161);op(4,61);word(53);word(3164);word(3162);
    let middle=scale(plus(start,stop),0.5);
    let toLight=times3(sum3(delta,times3(v,middle)),lit(-1.0));
    let chordOffset=times3(v,scale(span,0.22));
    let ahead=diff3(toLight,chordOffset);let behind=sum3(toLight,chordOffset);
    let taps=beamVisibility(id,toLight,ahead,behind);
    let vis=plus(scale(taps.x,0.5),scale(plus(taps.y,taps.z),0.25));
    let laser=above(inv(scale(width,10.0)),0.5);
    let gain=branchValue(lit(0.423),lit(0.018),laser);
    // Henyey-Greenstein phase and Beer attenuation for the camera and lamp segments.
    let angle=plus(lit(1.09),scale(cosA,0.6));
    let phase=scale(ext(32,mulf(sq(angle),angle)),0.91);
    let extinction=ext(27,scale(plus(where,middle),-0.032));
    let integral=inv(ext(27,scale(span,-0.735)));
    let visibility=mulf(vis,mulf(phase,mulf(extinction,integral)));
    let brightness=mulf(gain,mulf(component(a,3),mulf(mulf(fog,visibility),lit(2.61))));
    let energy=pathMerge(times3(unpackRay(c),brightness),gray(lit(0.0)),end,miss);
    return vector(energy.x,energy.y,energy.z,lit(0.0));
}
fn beamBranch(extra:i64){
    if !shadowed(){return;}
    let beam=above(component(22,3),3.9);let active=fresh();let next=fresh();
    op(3,247);word(next);word(0);op(4,250);word(beam);word(active);word(next);
    op(2,248);word(active);save4(13,beamColor());
    if extra==1{save4(3100,vector(lit(0.0),lit(0.0),lit(0.0),lit(0.0)));}
    op(1,253);op(2,248);word(next);
}

// Append three 18 by 18 layers of nine-bit masks to the light uniform.
// Each row has a one-cell border to retain light across the atlas edge.
fn markLightCells(id:i64,layer:i64,x0:f64,x1:f64,z0:f64,z1:f64){
    let cx=id%16;let cz=id/16;
    var z=cz-1;while z<=cz+1{
        let bottom= -61.0+2.5*(z as f64);
        if bottom<=z1 && bottom+2.5>=z0{
            var x=cx-1;while x<=cx+1{
                let left=44.0+2.5*(x as f64);
                if left<=x1 && left+2.5>=x0{
                    let bit=(cz-z+1)*3+cx-x+1;
                    let p=3100+324*layer+18*(z+1)+x+1;
                    lightRecords[p]=((lightRecords[..][p] as i64)|(1<<bit)) as f32;
                }
                x+=1;
            }
        }
        z+=1;
    }
}
fn projectSlab(id:i64,layer:i64,near:f64,far:f64){
    if far<near{return;}
    let x=projectValue(id,0);let z=projectValue(id,2);
    let dx=projectValue(id,4);let dz=projectValue(id,5);let radius=projectValue(id,6);
    // Axis offset and cone radius are linear in throw. Include a 1 mm
    // tolerance on all sides for float32 projection at cell boundaries.
    let x0=x+minf(near*(dx-radius),far*(dx-radius))-0.001;
    let x1=x+maxf(near*(dx+radius),far*(dx+radius))+0.001;
    let z0=z+minf(near*(dz-radius),far*(dz-radius))-0.001;
    let z1=z+maxf(near*(dz+radius),far*(dz+radius))+0.001;
    markLightCells(id,layer,x0,x1,z0,z1);
}
fn buildLightGrid(){
    var i:i64=3100;while i<areaBase{lightRecords[i]=0.0;i+=1;}
    i=0;while i<256{
        if projectValue(i,3)>0.0{
            let y=projectValue(i,1);
            // No lower height bound below the stage, retain every active neighbor.
            markLightCells(i,0,-1000000.0,1000000.0,-1000000.0,1000000.0);
            projectSlab(i,1,maxf(0.31,y-3.0),y);
            projectSlab(i,2,0.31,y-3.0);
        }
        i+=1;
    }
}
fn projectorCandidates(x:i64,z:i64,y:i64)->i64{
    if !lightGrid{return asIndex(lit(511.0));}
    let layer=branchValue(branchValue(lit(2.0),lit(1.0),above(y,3.0)),lit(0.0),above(y,0.0));
    let cell=plus(plus(x,lit(1.0)),scale(plus(z,lit(1.0)),18.0));
    let bound=ext2(40,ext(4,subf(x,lit(7.5))),ext(4,subf(z,lit(7.5))));
    let offset=branchValue(lit(0.0),plus(cell,scale(layer,324.0)),above(bound,8.5));
    let quarter=scale(offset,0.25);
    let row=lightRow(asIndex(plus(lit(775.0),ext(8,quarter))));
    let slot=asIndex(scale(ext(10,quarter),4.0));
    let mask=fresh();op(5,77);word(3);word(mask);word(row);word(slot);
    return asIndex(branchValue(lit(0.0),mask,above(bound,8.5)));
}
