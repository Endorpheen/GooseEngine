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
