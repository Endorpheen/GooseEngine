// Fixed 11 by 7 fabric lattice, pinned down the hoist. The transverse wave
// equation couples warp, weft and shear neighbors. Damp the velocity, not position.
var clothZ:f64[1540];var clothSpeed:f64[1540];var clothClock:f64=0.0;
fn fabricTick(t:f64){
    var elapsed=clamp(t-clothClock,0.0,0.08);clothClock=t;
    while elapsed>0.000001{
        let dt=minf(elapsed,0.009);elapsed-=dt;
        var k:i64=0;while k<20{
            let start=k*77;let gust=t*5.7+(k as f64)*0.73;
            var j:i64=0;while j<7{
                var i:i64=1;while i<11{
                    let u=start+i+j*11;let here=clothZ[..][u];var next=here;if i<10{next=clothZ[..][u+1];}
                    let horizontal=clothZ[..][u-1]+next-2.0*here;
                    var vertical:f64=0.0;var shear:f64=0.0;
                    if j>0{vertical+=clothZ[..][u-11]-here;shear+=clothZ[..][u-12]-here;}
                    if j<6{vertical+=clothZ[..][u+11]-here;shear+=clothZ[..][u+10]-here;}
                    let phase=gust-(i as f64)*0.73+0.319*(j as f64);
                    let wind=14.62*sin(phase)+5.71*cos(phase*1.83-t*3.0);
                    let force=136.0*horizontal+57.0*vertical+12.0*shear+wind-4.83*clothSpeed[..][u]-7.3*here;
                    clothSpeed[u]=clothSpeed[..][u]+dt*force;i+=1;
                }
                j+=1;
            }
            var i:i64=1;while i<77{let u=start+i;clothZ[u]=clothZ[..][u]+clothSpeed[..][u]*dt;i+=1;}
            k+=1;
        }
    }
}
fn clothPose(flag:i64,wave:f64){
    var j:i64=0;while j<7{
        var i:i64=0;var span:f64=0.0;
        while i<=10{
            let u=j*11+i;let depth=clothZ[..][flag*77+u];
            if i>0{
                let dz=depth-clothZ[..][flag*77+u-1];
                span+=sqrt(maxf(0.001,0.0324-dz*dz));
            }
            let f=(i as f64)*0.1;let y=1.13+0.18*(j as f64);
            let sag= -0.158*f*f+0.046*f*wave-0.053*f*absf(depth);
            poseJoint(1+u,0,joint(f*1.8,y,0.0),joint(span-f*1.8,sag,depth),0.0,0.0,0.0,1.0,1.0);i+=1;
        }
        j+=1;
    }
}

// Map a flat pattern over a rectangular support. Beyond the inset edge,
// arc length follows a quarter circle, then continues down the side.
// Combining both excesses radially keeps the corner a single surface.
fn drapeOver(p:Joint,halfWidth:f64,front:f64,radius:f64,flare:f64)->Joint{
    let dx=maxf(0.0,absf(p.x)-halfWidth+0.4*radius);
    let dz=maxf(0.0,front-p.z+0.4*radius);
    let length=sqrt(dx*dx+dz*dz);
    if length<0.0000001{return p;}
    let angle=minf(length/radius,1.57079632679);
    let hanging=maxf(0.0,length-radius*1.57079632679);
    let reach=radius*sin(angle)+hanging*flare;
    let drop=radius*(1.0-cos(angle))+hanging;
    var side=1.0;if p.x<0.0{side= -1.0;}
    let shift=(reach-length)/length;
    return joint(p.x+side*dx*shift,p.y-drop,p.z-dz*shift);
}
// Two fabric patches meet on the same perimeter. Toward the corners,
// the decreasing section thickness leaves a pinched seam.
fn cushionPoint(center:Joint,extent:Joint,u:f64,v:f64,side:f64,seed:f64)->Joint{
    let a=u*u*u*u;let b=v*v*v*v;
    let profile=sqrt(maxf(0.0,(1.0-a)*(1.0-b)));
    let pleat=0.11*a*sin(26.0*v+seed+3.0*u)+0.089*b*sin(31.0*u+2.7*v-seed);
    let dent=0.24/(1.0+12.0*(u-0.21)*(u-0.21)+9.0*(v+0.18)*(v+0.18));
    let seam=0.09*u*v+0.057*sin(4.3*u+seed)*b;
    var loft=1.0+pleat-dent;
    if side<0.0{loft=0.99-0.14*(a+b)+seam;}
    return joint(center.x+extent.x*u*(1.0-0.116*b),center.y+extent.y*(seam+side*profile*loft),center.z+extent.z*v*(1.0-0.116*a));
}
// Three position rows and two normal rows, streamed in fixed Goose arrays.
// The first and last samples use one-sided tangents.
fn patchNormal(p:const Joint[:],row:i64,col:i64,cols:i64,last:i64)->Joint{
    let base=(row%3)*64;
    var l=col;var r=col;if col>0{l-=1;}if col<cols{r+=1;}
    var near=base;var far=base;
    if row>0{near=((row+2)%3)*64;}if row<last{far=((row+1)%3)*64;}
    return unitJoint(jcross(vectorTo(p[near+col],p[far+col]),vectorTo(p[base+l],p[base+r])));
}
fn patchVertex(p:Joint,n:Joint){
    curved(p.x,p.y,p.z,n.x,n.y,n.z);
}
fn patchBand(p:const Joint[:],n:const Joint[:],row:i64,cols:i64){
    let a=((row+2)%3)*64;let b=(row%3)*64;
    let u=((row+1)%2)*64;let v=(row%2)*64;
    var i:i64=0;while i<cols{
        patchVertex(p[a+i],n[u+i]);patchVertex(p[a+i+1],n[u+i+1]);patchVertex(p[b+i],n[v+i]);
        patchVertex(p[b+i],n[v+i]);patchVertex(p[a+i+1],n[u+i+1]);patchVertex(p[b+i+1],n[v+i+1]);
        i+=1;
    }
}
fn cushion(center:Joint,extent:Joint,seed:f64){
    var p:Joint[192];var n:Joint[128];
    var side:f64= -1.0;while side<=1.0{
        var j:i64=0;while j<=19{
            var i:i64=0;
            if j<=18{
                while i<=24{
                    p[(j%3)*64+i]=cushionPoint(center,extent,(i as f64)/12.0-1.0,(j as f64)/9.0-1.0,side,seed);i+=1;
                }
            }
            if j>0{
                let row=j-1;i=0;while i<=24{
                    let normal=patchNormal(p[..],row,i,24,18);
                    n[(row%2)*64+i]=joint(side*normal.x,side*normal.y,side*normal.z);i+=1;
                }
                if row>0{patchBand(p[..],n[..],row,24);}
            }
            j+=1;
        }
        side+=2.0;
    }
}

// A pleated sheet hangs from a row of equally spaced pins. Width is
// signed so two panels can open away from the same aperture.
struct HangingPanel {rail:Joint,width:f64,drop:f64,folds:i64,depth:f64,phase:f64}
fn hangingPoint(sheet:HangingPanel,u:f64,v:f64,t:f64,wind:f64,abovePoint:Joint,step:f64)->Joint{
    let angle=6.283185307179586*(sheet.folds as f64)*u;
    let sag=sin(0.5*angle);
    let anchor=sheet.rail;
    let x=anchor.x+u*sheet.width;
    if v==0.0{return joint(x,anchor.y-0.027*sag*sag,anchor.z+sheet.depth*sin(angle));}
    let phase=sheet.phase+t*1.83-3.1*v;
    let air=wind*v*v;
    let sway=air*(0.62*sin(phase)+0.23*sin(2.07*phase+3.1*u));
    let gather=v*(0.37*sin(5.13*u+sheet.phase)+0.19*sin(7.31*v+u*9.41));
    let fold=angle+gather+0.28*sway;
    let ripple=0.14*v*sin(2.0*fold+phase)+0.09*v*sin(3.0*fold-2.7*v);
    let desiredX=x+0.081*sway+0.023*v*sin(phase+2.7*u);
    let desiredZ=anchor.z+sheet.depth*(sin(fold)+ripple)-air*(0.103+0.062*sin(phase+u*1.73));
    // Project lateral motion onto the admissible disk, then solve the
    // vertical component to preserve each segment's rest length.
    let dx=desiredX-abovePoint.x;let dz=desiredZ-abovePoint.z;
    let ratio=minf(1.0,0.93*step/sqrt(dx*dx+dz*dz+0.000000000001));
    let dy=sqrt(maxf(0.0,step*step-ratio*ratio*(dx*dx+dz*dz)));
    return joint(abovePoint.x+dx*ratio,abovePoint.y-dy,abovePoint.z+dz*ratio);
}
// Estimate the open fraction of the front hemisphere across the pleats.
fn foldAccess(p:const Joint[:],base:i64,col:i64,cols:i64,n:Joint)->f64{
    var faceN=n;if n.z>0.0{faceN=joint(-n.x,-n.y,-n.z);}
    var side:i64= -1;var open=0.0;
    while side<=1{
        var horizon=0.0;var step:i64=1;while step<=7{
            let index=col+side*step;if index<0 || index>cols{break;}
            let delta=vectorTo(p[base+col],p[base+index]);
            horizon=maxf(horizon,jdot(faceN,delta)/maxf(0.000001,jlength(delta)));step+=2;
        }
        open+=0.5*sqrt(maxf(0.0,1.0-horizon*horizon));side+=2;
    }
    return open;
}
fn hangingSheet(stream:f32[:],paged:bool,sheet:HangingPanel,cols:i64,last:i64,t:f64,wind:f64,color:Joint){
    if cols<2 || cols>63 || last<2 || sheet.drop<=0.0{finish(242);}
    var p:Joint[192];var cache:f32[1024];
    var j:i64=0;while j<=last+1{
        if j<=last{
            let current=(j%3)*64;let prev=((j+2)%3)*64;
            var col:i64=0;while col<=cols{
                var prior=sheet.rail;if j>0{prior=p[..][prev+col];}
                p[current+col]=hangingPoint(sheet,(col as f64)/(cols as f64),(j as f64)/(last as f64),t,wind,prior,sheet.drop/(last as f64));
                col+=1;
            }
        }
        if j>0{
            let row=j-1;let bottom=(row%3)*64;
            let a=((row+1)%2)*64;let b=(row%2)*64;
            var i:i64=0;while i<=cols{
                let normal=patchNormal(p[..],row,i,cols,last);
                var uv=1.0;var tag:f64= -1.0;
                if smoothVanes{
                    uv=loftUV((i as f64)/(cols as f64)-0.5,(row as f64)/(last as f64)-0.5);
                    tag=0.34+0.018*(1.0-foldAccess(p[..],bottom,i,cols,normal));
                }
                clothSample(cache[..],b+i,p[..][bottom+i],normal,uv,tag);
                if row>0 && i>0{
                    var shade=1.0;
                    if row==1 || row==last || i==1 || i==cols{shade=0.69;}
                    let tint=joint(color.x*shade,color.y*shade,color.z*shade);
                    clothCell(stream,paged,((row-1)*cols+i-1)*6,cache[..],a+i,b+i,tint);
                }
                i+=1;
            }
        }
        j+=1;
    }
}

// Cache only two rows of transformed attributes. Resolve the band color
// on emission so adjacent strips can share a normal across a stitched seam.
fn clothSample(cache:f32[:],index:i64,p:Joint,n:Joint,uv:f64,tag:f64){
    var q=p;var normal=n;
    if sceneBend>0.0{
        q=scenePosition(p.x,p.y,p.z);normal=sceneNormal(p.x,p.y,p.z,n.x,n.y,n.z);
    }else{
        let k=1.0/sqrt(jdot(n,n)+0.000000001);normal=joint(n.x*k,n.y*k,n.z*k);
    }
    let i=index*8;
    cache[i]=q.x as f32;cache[i+1]=q.y as f32;cache[i+2]=q.z as f32;cache[i+3]=uv as f32;
    cache[i+4]=normal.z as f32;cache[i+5]=normal.x as f32;cache[i+6]=normal.y as f32;cache[i+7]=tag as f32;
}
// A worker owns the entire stream. The serial fallback reuses the 4096
// vertex staging page and uploads it before wrapping to the first vertex.
fn clothCopy(stream:f32[:],paged:bool,vertex:i64,cache:const f32[:],index:i64,color:Joint){
    var k=vertex*12;
    if paged{k=(vertex%4096)*12;}
    let i=index*8;
    stream[k]=cache[i];stream[k+1]=cache[i+1];stream[k+2]=cache[i+2];stream[k+3]=cache[i+3];
    stream[k+4]=(color.x*0.86) as f32;stream[k+5]=(color.y*0.86) as f32;stream[k+6]=(color.z*0.86) as f32;
    stream[k+7]=cache[i+4];stream[k+8]=cache[i+5];stream[k+9]=cache[i+6];stream[k+10]=0.18;stream[k+11]=cache[i+7];
    if paged && k+12==49152{uploadSerialPose(stream);}
}
fn clothCell(stream:f32[:],paged:bool,vertex:i64,cache:const f32[:],a:i64,b:i64,color:Joint){
    clothCopy(stream,paged,vertex,cache,a-1,color);clothCopy(stream,paged,vertex+1,cache,a,color);clothCopy(stream,paged,vertex+2,cache,b-1,color);
    clothCopy(stream,paged,vertex+3,cache,b-1,color);clothCopy(stream,paged,vertex+4,cache,a,color);clothCopy(stream,paged,vertex+5,cache,b,color);
}
