struct Reservoir {x:f64,z:f64,w:f64,d:f64,level:f64,bed:f64}
var reservoir:Reservoir;
fn overWater(x:f64,z:f64)->bool{
    return absf(x-reservoir.x)<reservoir.w && absf(z-reservoir.z)<reservoir.d;
}
fn swimColumn(x:f64,z:f64)->WaterColumn{
    if overWater(x,z){return WaterColumn{depth:reservoir.level-reservoir.bed,level:reservoir.level};}
    if runoffIce>0.96{return WaterColumn{depth:0.0,level:0.0};}
    return runoffColumn(x,z);
}
fn submerged()->bool{
    let water=swimColumn(eyeX,eyeZ);
    return water.depth>0.025 && eyeY<water.level;
}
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
    var h=0.0096*sin(x*1.52+z*0.69+t*1.56)+0.0056*sin(z*2.83-x*0.73-t*1.97)+0.0036*sin(x*3.1+z*2.7+t*2.41);
    var i:i64=0;while i<12{
        let r=ringsWater[..][i];i+=1;if r.power<=0.0{continue;}
        let dx=x-r.x;let dz=z-r.z;let d=sqrt(dx*dx+dz*dz);
        let edge=d-r.age*2.92;
        if absf(edge)<1.9{h+=r.power*(1.0-r.age/2.65)*cos(edge*6.8)/((1.0+edge*edge*4.8)*(1.0+d*0.37));}
    }
    return reservoir.level+h;
}
extern fn vkCmdBindIndexBuffer(cmd:i64,bufferHandle:i64,offset:i64,indexType:i32);
extern fn vkCmdDrawIndexed(cmd:i64,n:i32,instances:i32,start:i32,base:i32,first:i32);
var surfaceIndices:i64=0;var surfaceCount:i64=0;
fn prepareWaveIndices(){
    surfaceIndices=buffer(30720*4,64);let output=bindResource(read64(surfaceIndices),false);
    let dataRow=record(0);var j:i64=0;while j<80{
        var i:i64=0;while i<64{
            let k=j*65+i;put(dataRow,k);put(dataRow+4,k+65);put(dataRow+8,k+1);
            put(dataRow+12,k+1);put(dataRow+16,k+65);put(dataRow+20,k+66);
            memcpy(output+(j*64+i)*24,addr(dataRow),24);i+=1;
        }
        j+=1;
    }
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
    waterStart=countV;surfaceCount=0;runoffStart=countV;shoreStart=countV;runoffEnd=countV;
    if film!=0 && !arrivalShot(){return;}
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
    while j<=80{
        var i:i64=0;while i<=64{wetVertex(i,j,dx,dz);i+=1;}
        j+=1;
    }
    surfaceCount=countV-waterStart;density=18.0;runoffStart=countV;shoreStart=countV;runoffEnd=countV;
}
fn droplets(){
    var i:i64=0;while i<12{
        let r=ringsWater[..][i];i+=1;
        if r.power<0.042 || r.age>0.97{continue;}
        if r.age<0.39{crown(r);}
        var j:i64=0;while j<24{
            let a=(j as f64)*2.39996;let t=r.age;let speed=0.71+noise(a,r.x)*1.32;
            let x=r.x+speed*cos(a)*t;let z=r.z+speed*sin(a)*t;
            let y=reservoir.level+t*((1.5+noise(a,r.z)*2.61)*sqrt(r.power*5.0)-4.905*t);
            if y>reservoir.level{
                material(0.52,0.93,1.23,0.23);
                let u=0.007+0.009*noise(a,1.0);
                let stretch=absf((1.5+noise(a,r.z)*2.61)*sqrt(r.power*5.0)-9.81*t);
                oval(x,y,z,u,u*(1.0+0.53*stretch),u,0.32*u*cos(a),0.17,6);
            }
            j+=1;
        }
    }
}
// Linear attenuation coefficients in inverse metres, with a turquoise scattering source.
fn waterThroughput(len:i64)->Ray{
    let distance=ext2(37,len,lit(48.0));
    return Ray{x:ext(27,scale(distance,-0.314)),y:ext(27,scale(distance,-0.097)),z:ext(27,scale(distance,-0.057))};
}
fn medium(light:Ray,len:i64)->Ray{
    let k=waterThroughput(len);
    return Ray{x:blend(lit(0.008),light.x,k.x),y:blend(lit(0.137),light.y,k.y),z:blend(lit(0.19),light.z,k.z)};
}
// A locally horizontal interface bends each incoming celestial ray.
fn downwelling(source:Ray,dir:Ray,depth:i64)->Ray{
    let cosine=sat(dir.y);let eta=lit(0.75018755);
    let refracted=ext(31,inv(mulf(sq(eta),inv(sq(cosine)))));
    let s=mulf(eta,cosine);let p=mulf(eta,refracted);
    let rs=divf(subf(s,refracted),plus(s,refracted));
    let rp=divf(subf(cosine,p),plus(cosine,p));
    let transmitted=inv(scale(plus(sq(rs),sq(rp)),0.5));
    return times3(product(source,waterThroughput(divf(depth,refracted))),transmitted);
}
var waterTransmission:bool=false;
// Paraxial focusing of a vertical source. Differentiate the refracted
// footprint on the receiver plane using the surface wave curvature.
fn curvature(h:Ray,phase:i64,amplitude:f64,kx:f64,kz:f64)->Ray{
    let wave=ext(13,phase);
    return sum3(h,Ray{x:scale(wave,-amplitude*kx*kx),y:scale(wave,-amplitude*kx*kz),z:scale(wave,-amplitude*kz*kz)});
}
fn wavePhase(x:i64,z:i64,t:i64,kx:f64,kz:f64,speed:f64)->i64{
    return plus(plus(scale(x,kx),scale(z,kz)),scale(t,speed));
}
fn causticFlux(x:i64,z:i64,t:i64,depth:i64)->i64{
    var h=gray(lit(0.0));
    h=curvature(h,wavePhase(x,z,t,1.52,0.69,1.56),0.0096,1.52,0.69);
    h=curvature(h,wavePhase(x,z,t,-0.73,2.83,-1.97),0.0056,-0.73,2.83);
    h=curvature(h,wavePhase(x,z,t,3.1,2.7,2.41),0.0036,3.1,2.7);
    h=curvature(h,wavePhase(x,z,t,16.8,9.253,1.96),0.000737,16.8,9.253);
    h=curvature(h,wavePhase(x,z,t,-14.13,25.86,2.55),0.000391,-14.13,25.86);
    let spread=scale(ext2(40,lit(0.0),depth),0.24981245);
    let jac=subf(mulf(plus(lit(1.0),mulf(spread,h.x)),plus(lit(1.0),mulf(spread,h.z))),sq(mulf(spread,h.y)));
    // A finite emitter regularizes the singularity at a fold.
    return ext(32,plus(sq(jac),lit(0.0289)));
}
fn liquidColor()->i64{
    if inspectPass==21{indirectWater=gray(lit(0.0));waterAlpha=lit(1.0);return packRay(indirectWater);}
    if runoffPass && shadowed(){loadShadowMaps();}
    waterAlpha=lit(3.0);
    let param=pushRow(4);let t=component(param,3);
    let pos=unpackRay(23);let viewer=diff3(unpackRay(param),pos);let view=norm(viewer);
    let under=above(scale(component(pushRow(7),3),-1.0),0.5);
    let a=plus(plus(scale(pos.x,16.8),scale(pos.z,9.253)),scale(t,1.96));
    let b=plus(subf(scale(pos.z,25.86),scale(pos.x,14.13)),scale(t,2.55));
    let sheetNormal=times3(norm(sum3(unpackRay(21),Ray{x:plus(scale(ext(14,a),-0.01238),scale(ext(14,b),0.00553)),y:lit(0.0),z:plus(scale(ext(14,b),-0.01011),scale(ext(14,a),-0.00682))})),branchValue(lit(-1.0),lit(1.0),under));
    let detached=above(scale(component(22,3),-1.0),0.5);
    let radial=norm(Ray{x:component(22,0),y:component(22,1),z:component(21,3)});
    var n=chooseRay(detached,times3(radial,ext(6,dp(radial,view))),sheetNormal);
    if runoffPass{n=runoffNormal(n,pos,t);}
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
    let bed=branchValue(subf(pos.y,lit(0.038)),component(22,2),detached);
    let path=divf(subf(pos.y,bed),ext2(40,lit(0.13),scale(transmitted.y,-1.0)));
    let base=sum3(pos,times3(transmitted,path));
    let grid=ext2(37,ext(10,scale(base.x,2.0)),ext(10,scale(base.z,2.0)));
    let diffuse=plus(plus(lit(0.17),scale(sat(scale(grid,18.0)),0.24)),scale(causticFlux(base.x,base.z,t,subf(pos.y,bed)),0.24));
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
        let reflectedStart=sum3(pos,times3(n,lit(0.016)));
        mirror=bouncePath(reflectedStart,reflected,lamp,seed,depth,emptyHit());
        if plumeRays{mirror=reflectPlumes(reflectedStart,reflected,mirror,airSegment());}
        let indirectMirror=indirectWater;
        let done=fresh();let miss=fresh();pathBranch(above(discriminant,0.0),done,miss);
        waterTransmission=true;
        // The pool offset would start below the bed in centimetre-deep rainwater.
        var bias=0.016;if runoffPass{bias=0.00035;}
        let refracted=bouncePath(diff3(pos,times3(n,lit(bias))),transmitted,lamp,plus(seed,lit(0.672)),depth,emptyHit());
        waterTransmission=false;
        if rayMode==3{
            through=waterMerge(refracted,gray(lit(0.0)),indirectWater,done,miss,transmitted,false,0);
            indirectWater=sum3(times3(indirectMirror,f),times3(indirectWater,inv(f)));
        }else{through=pathMerge(refracted,gray(lit(0.0)),done,miss);}
    }else if runoffPass{
        // Approximate the first refracted hit on the local bed plane.
        // No indoor tile or ceiling pattern belongs in an outdoor sheet.
        let depth=ext2(40,lit(0.0),subf(pos.y,bed));
        let down=chooseRay(under,reflected,transmitted);
        let travel=divf(depth,ext2(40,lit(0.13),scale(down.y,-1.0)));
        let hit=sum3(pos,times3(down,travel));
        let soil=forestBed(hit.x,hit.z,above(lit(1.0),0.0));
        // Match the terrain vertex tint and squared albedo at a traced hit.
        let tint=times3(product(soil,Ray{x:lit(0.38),y:lit(0.435),z:lit(0.218)}),lit(0.93*0.74));
        let up=Ray{x:lit(0.0),y:lit(1.0),z:lit(0.0)};
        let off=above(lit(0.0),0.5);
        waterTransmission=true;
        let sun=solarLighting(hit,up,view,lit(1.0),viewer,t,off,depth,up,off);
        waterTransmission=false;
        let fill=plus(lit(0.09),scale(sat(scale(orbitalDay(t),3.0)),0.24));
        var rain=lit(0.0);var bolt=lit(0.0);
        if shadowed(){let weather=lightRow(43);rain=component(weather,2);bolt=component(weather,3);}
        let flash=times3(Ray{x:lit(0.49),y:lit(0.71),z:lit(1.0)},bolt);
        let incident=sum3(times3(sum3(times3(sun,lit(0.72)),gray(fill)),inv(scale(rain,0.21))),flash);
        let pigment=times3(product(tint,tint),inv(scale(rain,0.24)));
        let flux=causticFlux(hit.x,hit.z,t,depth);
        let bottom=times3(product(pigment,incident),plus(lit(0.42),scale(flux,0.58)));
        let sky=sum3(times3(celestialDome(chooseRay(under,transmitted,reflected),t),inv(scale(rain,0.76))),times3(flash,lit(2.7)));
        let sediment=sum3(product(bottom,waterThroughput(travel)),product(medium(gray(lit(0.0)),travel),incident));
        mirror=chooseRay(under,sediment,sky);
        through=chooseRay(under,sky,sediment);
    }else{
        through=chooseRay(under,mirror,through);
    }
    if inspectPass==15{
        indirectWater=gray(lit(0.0));
        if runoffPass && !fullRunoff{return blendShore(pos,mirror,lit(0.0));}
        return vector(mirror.x,mirror.y,mirror.z,ext(31,dp(viewer,viewer)));
    }
    let clear=sum3(times3(mirror,f),times3(through,inv(f)));
    let highlight=ext2(26,sat(dp(reflected,Ray{x:lit(-0.49),y:lit(0.75),z:lit(-0.43)})),lit(63.0));
    let foam=plus(scale(sq(inv(cosI)),0.72),scale(highlight,3.8));
    let waterLayer=chooseRay(detached,sum3(clear,Ray{x:scale(foam,0.68),y:scale(foam,0.86),z:foam}),clear);
    let iceMask=branchValue(sat(component(22,0)),lit(0.0),above(component(22,3),0.25));
    let frost=plus(lit(0.34),scale(field(scale(pos.x,14.2),scale(pos.z,14.2)),0.27));
    let energy=sum3(times3(waterLayer,inv(scale(iceMask,0.63))),times3(Ray{x:lit(0.54),y:lit(0.77),z:lit(0.98)},mulf(iceMask,frost)));
    if fullRunoff{
        waterAlpha=plus(n.y,plus(scale(n.x,0.44),scale(n.z,0.19)));
        return vector(energy.x,energy.y,energy.z,ext(31,dp(viewer,viewer)));
    }
    if runoffPass{return blendShore(pos,energy,iceMask);}
    return vector(energy.x,energy.y,energy.z,ext(31,dp(viewer,viewer)));
}
// Merge both branches at the same control-flow join so the first intersection
// remains sharp and only stochastic continuation energy enters reconstruction.
var indirectWater:Ray;
fn waterMerge(directHit:Ray,background:Ray,tail:Ray,end:i64,miss:i64,direction:Ray,skyMiss:bool,extent:i64)->Ray{
    var direct:i64=0;if extent!=0{direct=vector(directHit.x,directHit.y,directHit.z,extent);}else{direct=packRay(directHit);}
    let bounce=packRay(tail);let yes=fresh();
    op(2,249);word(yes);op(2,248);word(yes);op(2,249);word(end);
    op(2,248);word(miss);
    var radiance=background;var from=miss;
    if skyMiss{
        let join=fresh();let deep=fresh();
        let distant=medium(gray(lit(0.0)),lit(48.0));
        pathBranch(airSegment(),join,deep);
        var dim=lit(1.0);var flash=lit(0.0);
        if shadowed(){let weather=lightRow(43);dim=inv(scale(component(weather,2),0.76));flash=component(weather,3);}
        let skyLight=celestialDome(direction,component(pushRow(4),3));
        let daylight=sum3(times3(skyLight,dim),times3(Ray{x:lit(1.323),y:lit(1.917),z:lit(2.7)},flash));
        radiance=pathMerge(daylight,distant,join,deep);from=join;
    }
    var sky:i64=0;if extent!=0{sky=vector(radiance.x,radiance.y,radiance.z,lit(88.0));}else{sky=packRay(radiance);}
    let black=packRay(gray(lit(0.0)));
    op(2,249);word(end);op(2,248);word(end);
    let primary=fresh();let secondary=fresh();
    op(7,245);word(4);word(primary);word(direct);word(yes);word(sky);word(from);
    op(7,245);word(4);word(secondary);word(bounce);word(yes);word(black);word(from);
    if extent!=0{reflectionLimit=component(primary,3);}
    indirectWater=unpackRay(secondary);return unpackRay(primary);
}
fn crownPoint(r:Ripple,a:f64,f:f64){
    let shape=0.74+0.13*sin(a*7.0)+0.061*cos(a*13.0)+0.08*sin(a*5.0+9.0*r.age);
    let lift=sin(3.141592654*r.age/0.39);
    let radius=0.062+r.age*1.92+lift*(0.092*sin(f*4.3)+0.18*f*f)*shape;
    let y=reservoir.level-0.057+lift*r.power*1.76*shape*f;
    curved(r.x+radius*cos(a),y,r.z+radius*sin(a),cos(a),0.12-f*0.64+0.29*cos(4.3*f)+0.16*sin(a*7.0),sin(a));
}
fn crown(r:Ripple){
    var i:i64=0;while i<72{
        let a=(i as f64)*0.087266463;let b=a+0.087266463;
        var j:i64=0;while j<6{
            let u=(j as f64)/6.0;let v=u+1.0/6.0;
            material(0.14+u*0.68,0.56+u*0.62,0.69+u*0.67,0.29);
            crownPoint(r,a,u);crownPoint(r,b,u);crownPoint(r,a,v);
            crownPoint(r,b,u);crownPoint(r,b,v);crownPoint(r,a,v);j+=1;
        }
        i+=1;
    }
}
