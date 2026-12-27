struct Reservoir {x:f64,z:f64,w:f64,d:f64,level:f64,bed:f64}
var reservoir:Reservoir;
fn overWater(x:f64,z:f64)->bool{
    return absf(x-reservoir.x)<reservoir.w && absf(z-reservoir.z)<reservoir.d;
}
fn submerged()->bool{return overWater(eyeX,eyeZ) && eyeY<reservoir.level;}
struct Ripple {x:f64,z:f64,age:f64,power:f64}
var ringsWater:Ripple[12];var waveSlot:i64=0;var wakeTimer:f64=0.0;
fn disturb(x:f64,z:f64,power:f64){
    if !overWater(x,z){return;}
    ringsWater[waveSlot]=Ripple{x:x,z:z,age:0.0,power:power};
    waveSlot=(waveSlot+1)%12;
}
fn waterTick(dt:f64,oldX:f64,oldZ:f64,oldFeet:f64){
    var i:i64=0;while i<12{
        if ringsWater[..][i].power>0.0{
            ringsWater[i].age=ringsWater[..][i].age+dt;
            if ringsWater[..][i].age>2.65{ringsWater[i].power=0.0;}
        }
        i+=1;
    }
    wakeTimer-=dt;
    if !overWater(eyeX,eyeZ){return;}
    if oldFeet>=reservoir.level && feet<reservoir.level{
        disturb(eyeX,eyeZ,0.22);soundAt(23,eyeX,eyeY,eyeZ,1.24);wakeTimer=0.24;
    }
    if wakeTimer<0.0 && feet<reservoir.level && absf(eyeX-oldX)+absf(eyeZ-oldZ)>0.001{
        disturb(eyeX,eyeZ,0.073);wakeTimer=0.31;
        soundAt(23,eyeX,eyeY,eyeZ,0.21);
    }
}
fn poolHeight(x:f64,z:f64,t:f64)->f64{
    var h=0.024*sin(x*1.52+z*0.69+t*1.56)+0.014*sin(z*2.83-x*0.73-t*1.97)+0.009*sin(x*3.1+z*2.7+t*2.41);
    var i:i64=0;while i<12{
        let r=ringsWater[..][i];i+=1;if r.power<=0.0{continue;}
        let dx=x-r.x;let dz=z-r.z;let d=sqrt(dx*dx+dz*dz);
        let edge=d-r.age*2.92;
        if absf(edge)<1.9{h+=r.power*(1.0-r.age/2.65)*cos(edge*6.8)/((1.0+edge*edge*4.8)*(1.0+d*0.37));}
    }
    return reservoir.level+h;
}
var waterGrid:f64[5561];
var waterStart:i64=0;var waterPipe:i64=0;var waterLayout:i64=0;var liquidPass:bool=false;
fn wetVertex(i:i64,j:i64,dx:f64,dz:f64){
    let k=(j+1)*67+i+1;
    let x=reservoir.x-reservoir.w+dx*(i as f64);let z=reservoir.z-reservoir.d+dz*(j as f64);
    let nx=(waterGrid[..][k-1]-waterGrid[..][k+1])/(2.0*dx);
    let nz=(waterGrid[..][k-67]-waterGrid[..][k+67])/(2.0*dz);
    material(nx,1.0,nz,reservoir.bed);
    point(x,waterGrid[..][k],z,x,z,1.0);
}
fn waterMesh(t:f64){
    waterStart=countV;
    if film!=0{return;}
    let vx=reservoir.x-eyeX;let vz=reservoir.z-eyeZ;let vySurface=reservoir.level-eyeY;
    let forward=vx*sin(yaw)+vz*cos(yaw);let d=forward*cos(pitch)+vySurface*sin(pitch);
    let radius=sqrt(reservoir.w*reservoir.w+reservoir.d*reservoir.d+1.0);
    let extent=(width as f64)/(height as f64)/1.48;
    if d< -radius || absf(vx*cos(yaw)-vz*sin(yaw))>d*extent+radius*sqrt(1.0+extent*extent) || absf(vySurface*cos(pitch)-forward*sin(pitch))>d/1.48+radius*1.21{return;}
    let dx=reservoir.w/32.0;let dz=reservoir.d/40.0;
    var j:i64= -1;
    while j<=81{
        var i:i64= -1;while i<=65{
            let x=reservoir.x-reservoir.w+dx*(i as f64);let z=reservoir.z-reservoir.d+dz*(j as f64);
            waterGrid[(j+1)*67+i+1]=poolHeight(x,z,t);i+=1;
        }
        j+=1;
    }
    surfaceMode=0.0;density=1.0;j=0;
    while j<80{
        var i:i64=0;while i<64{
            wetVertex(i,j,dx,dz);wetVertex(i,j+1,dx,dz);wetVertex(i+1,j,dx,dz);
            wetVertex(i+1,j,dx,dz);wetVertex(i,j+1,dx,dz);wetVertex(i+1,j+1,dx,dz);
            i+=1;
        }
        j+=1;
    }
    density=18.0;
}
fn droplets(){
    var i:i64=0;while i<12{
        let r=ringsWater[..][i];i+=1;
        if r.power<0.042 || r.age>0.63{continue;}
        var j:i64=0;while j<24{
            let a=(j as f64)*2.39996;let t=r.age;let speed=0.87+noise(a,r.x)*1.32;
            let x=r.x+speed*cos(a)*t;let z=r.z+speed*sin(a)*t;
            let y=reservoir.level+t*((1.5+noise(a,r.z)*2.61)*sqrt(r.power*5.0)-5.9*t);
            if y>reservoir.level{
                material(0.52,0.93,1.23,0.23);
                let u=0.007+0.009*noise(a,1.0);
                meshTriangle(x-u,y,z,x+u,y,z+u,x,y+u*2.7,z-u);
            }
            j+=1;
        }
    }
}
// Linear attenuation coefficients in inverse metres, with a turquoise scattering source.
fn medium(light:Ray,len:i64)->Ray{
    let distance=ext2(37,len,lit(48.0));
    return Ray{x:blend(lit(0.008),light.x,ext(27,scale(distance,-0.48))),y:blend(lit(0.137),light.y,ext(27,scale(distance,-0.134))),z:blend(lit(0.19),light.z,ext(27,scale(distance,-0.081)))};
}
fn causticFlux(x:i64,z:i64,t:i64)->i64{
    let a=ext(13,plus(plus(scale(x,2.4),scale(z,1.3)),scale(t,1.71)));
    let b=ext(14,plus(subf(scale(z,3.54),scale(x,1.61)),plus(a,scale(t,1.34))));
    let c=ext(13,plus(plus(scale(x,6.17),scale(z,4.27)),scale(b,1.67)));
    return falloff(scale(sq(plus(plus(a,b),scale(c,0.28))),38.0));
}
var waterTransmission:bool=false;
fn liquidColor()->i64{
    let param=pushRow(4);let t=component(param,3);
    let pos=unpackRay(23);let viewer=diff3(unpackRay(param),pos);let view=norm(viewer);
    let under=above(scale(component(pushRow(7),3),-1.0),0.5);
    let a=plus(plus(scale(pos.x,6.3),scale(pos.z,3.47)),scale(t,1.96));
    let b=plus(subf(scale(pos.z,9.7),scale(pos.x,5.3)),scale(t,2.55));
    let n=times3(norm(sum3(unpackRay(21),Ray{x:scale(ext(14,a),0.033),y:lit(0.0),z:scale(ext(14,b),0.027)})),branchValue(lit(-1.0),lit(1.0),under));
    let cosI=sat(dp(n,view));let eta=branchValue(lit(1.333),lit(0.75018755),under);
    let discriminant=inv(mulf(sq(eta),inv(sq(cosI))));
    let cosT=ext(31,sat(discriminant));
    let reflected=diff3(times3(n,scale(cosI,2.0)),view);
    let transmitted=diff3(times3(n,subf(mulf(eta,cosI),cosT)),times3(view,eta));
    // Unpolarized Fresnel reflectance and Snell refraction, including total internal reflection.
    let s=mulf(eta,cosI);let p=mulf(eta,cosT);
    let rs=divf(subf(s,cosT),ext2(40,lit(0.00001),plus(s,cosT)));
    let rp=divf(subf(cosI,p),ext2(40,lit(0.00001),plus(cosI,p)));
    let f=branchValue(scale(plus(sq(rs),sq(rp)),0.5),lit(1.0),above(discriminant,0.0));
    let bed=component(22,2);
    let path=divf(subf(pos.y,bed),ext2(40,lit(0.13),scale(transmitted.y,-1.0)));
    let base=sum3(pos,times3(transmitted,path));
    let grid=ext2(37,ext(10,scale(base.x,2.0)),ext(10,scale(base.z,2.0)));
    let diffuse=plus(plus(lit(0.17),scale(sat(scale(grid,18.0)),0.24)),scale(causticFlux(base.x,base.z,t),0.49));
    var through=medium(gray(diffuse),path);
    let ceiling=sum3(pos,times3(reflected,divf(lit(11.9),ext2(40,lit(0.04),reflected.y))));
    let phase=subf(scale(ceiling.x,1.25663706),lit(5.02654824));
    let band=plus(ext(4,deriv(phase,207)),ext(4,deriv(phase,208)));
    let strip=blend(falloff(scale(inv(ext(14,phase)),39.8)),lit(0.112),sat(scale(band,1.46)));
    var mirror=Ray{x:plus(lit(0.18),scale(strip,1.3)),y:plus(lit(0.26),scale(strip,1.81)),z:plus(lit(0.42),scale(strip,2.12))};
    indirectWater=gray(lit(0.0));
    if rayMode>=2{
        var depth:i64=1;if rayMode==3{depth=3;}
        let lamp=unpackRay(pushRow(5));let seed=hash2(pos.x,pos.z);
        mirror=bouncePath(sum3(pos,times3(n,lit(0.016))),reflected,lamp,seed,depth);
        let indirectMirror=indirectWater;
        let done=fresh();let miss=fresh();pathBranch(above(discriminant,0.0),done,miss);
        waterTransmission=true;
        let refracted=bouncePath(diff3(pos,times3(n,lit(0.016))),transmitted,lamp,plus(seed,lit(0.672)),depth);
        waterTransmission=false;
        if rayMode==3{
            through=waterMerge(refracted,gray(lit(0.0)),indirectWater,done,miss);
            indirectWater=sum3(times3(indirectMirror,f),times3(indirectWater,inv(f)));
        }else{through=pathMerge(refracted,gray(lit(0.0)),done,miss);}
    }else{
        through=chooseRay(under,mirror,through);
    }
    let energy=sum3(times3(mirror,f),times3(through,inv(f)));
    return vector(energy.x,energy.y,energy.z,ext(31,dp(viewer,viewer)));
}
// Merge both branches at the same control-flow join so the first intersection
// remains sharp and only stochastic continuation energy enters reconstruction.
var indirectWater:Ray;
fn waterMerge(directHit:Ray,background:Ray,tail:Ray,end:i64,miss:i64)->Ray{
    let direct=packRay(directHit);let bounce=packRay(tail);let yes=fresh();
    op(2,249);word(yes);op(2,248);word(yes);op(2,249);word(end);
    op(2,248);word(miss);let sky=packRay(background);let black=packRay(gray(lit(0.0)));
    op(2,249);word(end);op(2,248);word(end);
    let primary=fresh();let secondary=fresh();
    op(7,245);word(4);word(primary);word(direct);word(yes);word(sky);word(miss);
    op(7,245);word(4);word(secondary);word(bounce);word(yes);word(black);word(miss);
    indirectWater=unpackRay(secondary);return unpackRay(primary);
}
