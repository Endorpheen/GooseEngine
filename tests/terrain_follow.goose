// Optional capture-only readback. The ordinary frame never copies skin data
// to the host. A staged device reuses its otherwise empty skin upload ranges.
var auditGround:bool=false;
fn groundReadback(){
    if !auditArmor && (!auditGround || terrainEnd==0){return;}
    let sync=record(46);put(sync+16,64|4096);
    if !mappedScene{
        put(sync+20,2048);
        vkCmdPipelineBarrier(commands,2048|4096,4096,0,1,addr(sync),0,0,0,0);
        var i:i64=0;while i<jobCount{
            let job=skinJobs[..][i];i+=1;
            var padVertices:i64=0;
            if auditArmor{if job.first!=restStart[..][32]{continue;}padVertices=72;}
            else if job.first!=restStart[..][16] && job.first!=restStart[..][22] && job.first!=restStart[..][23]{continue;}
            wide(copyRegion,(job.output-padVertices)*48);wide(copyRegion+8,(job.output-padVertices)*48);wide(copyRegion+16,(job.count+padVertices)*48);
            vkCmdCopyBuffer(commands,read64(rayVertices),read64(vertices),1,addr(copyRegion));
        }
        put(sync+16,4096);
    }
    put(sync+20,8192);
    vkCmdPipelineBarrier(commands,2048|4096,16384,0,1,addr(sync),0,0,0,0);
}
fn mappedScalar(address:i64)->f64{
    var value:f32=0.0;
    memcpy(unsafe_c_bits(unsafe_c_address<c_ptr<f32>>(value)) as i64,address,4);
    return value as f64;
}
fn mappedPosition(i:i64)->Joint{
    let p=vertexMap+i*48;
    return joint(mappedScalar(p),mappedScalar(p+4),mappedScalar(p+8));
}
// Solve the plane from the actual three rendered positions. This also
// checks the GPU's nominal tile coordinate math against float32 rounding.
fn planeSample(a:Joint,b:Joint,c:Joint,x:f64,z:f64)->f64{
    let n=jcross(vectorTo(a,b),vectorTo(a,c));
    if !(absf(n.y)>0.000001){finish(191);}
    return a.y-((x-a.x)*n.x+(z-a.z)*n.z)/n.y;
}
fn groundReference(x:f64,z:f64)->f64{
    let g=terrainGrid;
    let u=(x-g.x)/g.side;let v=(z-g.z)/g.side;
    let tx=floor(u);let tz=floor(v);
    if tx<0.0 || tx>=(g.cols as f64) || tz<0.0 || tz>=(g.rows as f64){finish(191);}
    let fx=(u-tx)*(g.cells as f64);let fz=(v-tz)*(g.cells as f64);
    let cell=(floor(fz) as i64)*g.cells+(floor(fx) as i64);
    let tile=(tz as i64)*g.cols+(tx as i64);
    var first=g.first+6*(tile*g.cells*g.cells+cell);
    if fx-floor(fx)+fz-floor(fz)>1.0{first+=3;}
    return planeSample(mappedPosition(first),mappedPosition(first+1),mappedPosition(first+2),x,z);
}
fn verifyRootHeights(){
    if auditGround{verifyGroundBounds();}
    if !auditGround{return;}
    if terrainEnd==0{finish(191);}
    var i=terrainEnd;var samples:i64=0;var worst=0.0;var previous=0.0;var aboveSoil:i64=0;
    while i<jobCount{
        let job=skinJobs[..][i];i+=1;
        let shrub=job.first==restStart[..][22];
        if !shrub && job.first!=restStart[..][23]{continue;}
        let palette=skinMap+job.palette*16;
        let originX=mappedScalar(palette+28);let originZ=mappedScalar(palette+60);
        let oldBase=groundHeight(originX,originZ);
        var k:i64=0;while k<job.count{
            let index=job.first+k;let output=job.output+k;k+=1;
            let source=skinMap+index*48;
            if mappedScalar(source+44)<0.80 || mappedScalar(skinMap+bindLimit*48+16*index+8)!=0.0{continue;}
            let point=mappedPosition(output);if point.z<60.0{continue;}
            let ground=groundReference(point.x,point.z);
            let error=absf(point.y-mappedScalar(source+4)-ground);
            if !(error<100.0){finish(191);}
            var old=oldBase;if !shrub{old=groundHeight(point.x,point.z);}
            if old-ground>0.05{aboveSoil+=1;}
            previous=maxf(previous,absf(old-ground));worst=maxf(worst,error);samples+=1;
        }
    }
    logNum("Anchored vertex samples %ld\n\0",samples);
    logNum("Prior model above soil by over 5 cm %ld\n\0",aboveSoil);
    logNum("Prior model max error um %ld\n\0",(previous*1000000.0) as i64);
    logNum("Rendered plane max error um %ld\n\0",(worst*1000000.0) as i64);
    if samples==0 || worst>0.00025{finish(191);}
}

// Check every output, including vertices rejected by drawing. Deformation
// and ray queries still consume the full stream, so readback covers both.
fn verifyGroundBounds(){
    if !clipGround || clipSkin==0{return;}
    var i:i64=0;var samples:i64=0;var groups:i64=0;var outside:i64=0;
    while i<jobCount{
        let job=skinJobs[..][i];let base=i*6;i+=1;
        if job.first!=restStart[..][16] && job.first!=restStart[..][22] && job.first!=restStart[..][23]{continue;}
        let v=posedBoxes[..];
        if v[base+3]<0.0{finish(191);}
        groups+=1;if hiddenJob(i-1,false){outside+=job.count;}
        var k:i64=0;while k<job.count{
            let p=mappedPosition(job.output+k);k+=1;
            if !(absf(p.x-(v[base] as f64))<=(v[base+3] as f64)
                && absf(p.y-(v[base+1] as f64))<=(v[base+4] as f64)
                && absf(p.z-(v[base+2] as f64))<=(v[base+5] as f64)){finish(192);}
            samples+=1;
        }
    }
    logNum("Terrain and cover groups %ld\n\0",groups);
    logNum("Bounded GPU ground vertices %ld\n\0",samples);
    logNum("Outside camera ground vertices %ld\n\0",outside);
    if groups==0 || samples==0{finish(192);}
}

// Reconstruct each remaining rigid pose and
// emission independently of the GPU palette and inspect both pad boxes.
var auditArmor:bool=false;
fn collectTestArmor(){
    eyeX=armorX(3);eyeZ=armorZ(3);feet=armorY(3);armor=0;
    armorTick(0.01);if armor!=45 || armorTimer[..][3]<=0.0{finish(191);}
    feet=0.0;
}
fn verifyArmor(t:f64){
    if !skinReady || !forgedArmor{finish(191);}
    let c=cos(t*1.57);let s=sin(t*1.57);
    var i:i64=0;var checked:i64=0;var litCount:i64=0;var worst=0.0;
    var row:i64=0;while i<8{
        if armorTimer[..][i]>0.0{i+=1;continue;}
        if row>=jobCount{finish(191);}
        let job=skinJobs[..][row];row+=1;
        if job.first!=restStart[..][32] || job.count!=6744{finish(191);}
        let x=armorX(i);let z=armorZ(i);let floorY=armorY(i);
        let y=floorY+0.71+0.09*sin(t*2.7);let power=armorPower(i,t);
        var j:i64= -72;while j<job.count{
            let p=mappedPosition(job.output+j);
            if j<0 && dockPanels{
                let a=vertexMap+(job.output+j)*48;
                let dx=absf(p.x-x);let dz=absf(p.z-z);
                let edge=maxf(maxf(dx,dz),(dx+dz-0.854)/sqrt(2.0)+0.5);
                if !(absf(p.y-floorY-0.107)<0.00001 && absf(absf(edge-0.407)-0.018)<0.00001){finish(191);}
                if mappedScalar(a+44)!= -0.25 || absf(mappedScalar(a+24)-2.73)>0.00001{finish(191);}
            }else if j<0{
                var width=0.5;var h=0.042;var base=0.042;
                if j>= -36{width=0.38;h=0.0175;base=0.101;}
                if !(absf(absf(p.x-x)-width)<0.00001 && absf(absf(p.z-z)-width)<0.00001 && absf(absf(p.y-floorY-base)-h)<0.00001){finish(191);}
            }else{
                let src=skinMap+(job.first+j)*48;
                let u=mappedScalar(src);let v=mappedScalar(src+4);let w=mappedScalar(src+8);
                let error=jlength(vectorTo(p,joint(x+c*u-s*w,y+v,z+s*u+c*w)));
                if !(error<0.00001){finish(191);}worst=maxf(worst,error);
                var gain=1.0;
                if maxf(mappedScalar(src+16),mappedScalar(src+24))>1.43{gain=power;litCount+=1;}
                var k:i64=16;while k<=24{
                    let value=mappedScalar(vertexMap+(job.output+j)*48+k);
                    if !(absf(value-gain*mappedScalar(src+k))<0.00001){finish(191);}
                    k+=4;
                }
                checked+=1;
            }
            j+=1;
        }
        i+=1;
    }
    if row<7 || litCount!=420*row || (stridedSkin && (spacedRows<row || skinRows(0)!=row)){finish(191);}
    logNum("Armor vertices checked %ld\n\0",checked);logNum("Emissive vertices checked %ld\n\0",litCount);
    logNum("Maximum position error nm %ld\n\0",(worst*1000000000.0) as i64);
    logNum("Pad positions checked %ld\n\0",row*72);
    puts(cs("PASS independent pickup transforms, RGB gain and untouched pad positions\0"));
}
