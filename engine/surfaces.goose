// Axisymmetric surfaces with a continuous radial normal across sector seams.
fn revolve(x:f64,y:f64,z:f64,base:f64,tip:f64,h:f64,n:i64){
    let slope=(base-tip)/maxf(h,0.0001);
    var j:i64=0;
    while j<n{
        let a=6.283185307*(j as f64)/(n as f64);let b=6.283185307*((j+1) as f64)/(n as f64);
        let c=cos(a);let s=sin(a);let d=cos(b);let e=sin(b);
        curved(x+c*base,y,z+s*base,c,slope,s);
        curved(x+c*tip,y+h,z+s*tip,c,slope,s);
        curved(x+d*base,y,z+e*base,d,slope,e);
        curved(x+d*base,y,z+e*base,d,slope,e);
        curved(x+c*tip,y+h,z+s*tip,c,slope,s);
        curved(x+d*tip,y+h,z+e*tip,d,slope,e);j+=1;
    }
}
// Subdivide a wall before deforming the vertices so adjacent panels remain joined.
fn panelGrid(x:f64,y:f64,z:f64,w:f64,h:f64,cols:i64,rows:i64){
    let dx=w/(cols as f64);let dy=h/(rows as f64);
    var a:i64=0;while a<cols{
        var b:i64=0;while b<rows{
            face(x+dx*(a as f64),y+dy*(b as f64),z,dx,0.0,0.0,0.0,dy,0.0,0.94);
            b+=1;
        }
        a+=1;
    }
}
fn timber(){surfaceMode=0.17;material(0.55,0.324,0.173,0.154);}
fn textile(r:f64,g:f64,b:f64){surfaceMode=0.34;material(r,g,b,0.18);}
fn standardSurface(){surfaceMode=0.0;}
// Eight-sided plate with chamfered corners and a machined return edge.
fn billet(x:f64,y:f64,z:f64,w:f64,h:f64,d:f64,cut:f64){
    let u=w*0.5;let v=h*0.5;let t=d*0.5;
    var px:f64[8];var py:f64[8];
    px[0]= -u+cut;px[1]=u-cut;px[2]=u;px[3]=u;px[4]=u-cut;px[5]= -u+cut;px[6]= -u;px[7]= -u;
    py[0]= -v;py[1]= -v;py[2]= -v+cut;py[3]=v-cut;py[4]=v;py[5]=v;py[6]=v-cut;py[7]= -v+cut;
    var i:i64=0;
    while i<8{
        let j=(i+1)%8;let a=x+px[i];let b=y+py[i];let c=x+px[j];let e=y+py[j];
        face(a,b,z-t,c-a,e-b,0.0,0.0,0.0,d,0.76+0.22*sin((i as f64)*0.7854));
        point(x,y,z-t,0.0,0.0,0.86);point(a,b,z-t,a,b,0.86);point(c,e,z-t,c,e,0.86);
        point(x,y,z+t,0.0,0.0,0.72);point(a,b,z+t,a,b,0.72);point(c,e,z+t,c,e,0.72);
        i+=1;
    }
}
// Tubular cables with a local orthonormal frame.
fn tube(x:f64,y:f64,z:f64,a:f64,b:f64,c:f64,r:f64,segments:i64){
    let u=a-x;let v=b-y;let w=c-z;let length=sqrt(u*u+v*v+w*w);
    if length<0.00001{return;}
    let span=sqrt(u*u+w*w);var hx:f64=1.0;var hz:f64=0.0;
    if span>0.0001{hx=w/span;hz= -u/span;}
    let tx=v*hz/length;let ty=(w*hx-u*hz)/length;let tz= -v*hx/length;
    var i:i64=0;while i<segments{
        let p=(i as f64)*6.283185307/(segments as f64);
        let q=p+6.283185307/(segments as f64);
        let ax=r*(hx*cos(p)+tx*sin(p));let ay=r*ty*sin(p);let az=r*(hz*cos(p)+tz*sin(p));
        let bx=r*(hx*cos(q)+tx*sin(q));let by=r*ty*sin(q);let bz=r*(hz*cos(q)+tz*sin(q));
        face(x+ax,y+ay,z+az,u,v,w,bx-ax,by-ay,bz-az,0.76+0.21*sin(p));
        i+=1;
    }
}

// Sweep a circular section around an ellipse in an upright plane.
// Its in-plane normal follows the ellipse gradient, not the radial vector.
fn loopVertex(x:f64,y:f64,z:f64,ux:f64,uz:f64,w:f64,h:f64,r:f64,a:f64,b:f64){
    let ca=cos(a);let sa=sin(a);let cb=cos(b);let sb=sin(b);
    let invLength=1.0/sqrt(h*h*ca*ca+w*w*sa*sa);
    let lateral=h*ca*invLength*cb;let ny=w*sa*invLength*cb;
    let nx=ux*lateral-uz*sb;let nz=uz*lateral+ux*sb;
    curved(x+ux*w*ca+r*nx,y+h*sa+r*ny,z+uz*w*ca+r*nz,nx,ny,nz);
}
fn forgedLoop(x:f64,y:f64,z:f64,angle:f64,w:f64,h:f64,r:f64,steps:i64,sides:i64){
    let ux=cos(angle);let uz=sin(angle);
    let da=6.283185307/(steps as f64);let db=6.283185307/(sides as f64);
    var i:i64=0;while i<steps{
        let a=da*(i as f64);var j:i64=0;while j<sides{
            let b=db*(j as f64);
            loopVertex(x,y,z,ux,uz,w,h,r,a,b);
            loopVertex(x,y,z,ux,uz,w,h,r,a+da,b);
            loopVertex(x,y,z,ux,uz,w,h,r,a,b+db);
            loopVertex(x,y,z,ux,uz,w,h,r,a,b+db);
            loopVertex(x,y,z,ux,uz,w,h,r,a+da,b);
            loopVertex(x,y,z,ux,uz,w,h,r,a+da,b+db);
            j+=1;
        }
        i+=1;
    }
}

// A closed panel with matched subdivisions along every shared edge.
// Subdivide before applying the world deformation in point().
fn dividedFace(p:Joint,u:Joint,v:Joint,cols:i64,rows:i64,l:f64){
    var j:i64=0;while j<rows{
        let start=offsetJoint(p,v,j as f64);
        var i:i64=0;while i<cols{
            let q=offsetJoint(start,u,i as f64);
            face(q.x,q.y,q.z,u.x,u.y,u.z,v.x,v.y,v.z,l);i+=1;
        }
        j+=1;
    }
}
fn panelBlock(x:f64,y:f64,z:f64,w:f64,h:f64,d:f64,spacing:f64){
    let nx=1+((w/spacing) as i64);let ny=1+((h/spacing) as i64);let nz=1+((d/spacing) as i64);
    let p=joint(x-w*0.5,y-h*0.5,z-d*0.5);
    let u=joint(w/(nx as f64),0.0,0.0);let v=joint(0.0,h/(ny as f64),0.0);let t=joint(0.0,0.0,d/(nz as f64));
    dividedFace(p,u,v,nx,ny,0.83);dividedFace(offsetJoint(p,t,nz as f64),u,v,nx,ny,0.66);
    dividedFace(p,v,t,ny,nz,0.57);dividedFace(offsetJoint(p,u,nx as f64),v,t,ny,nz,0.72);
    dividedFace(p,u,t,nx,nz,0.38);dividedFace(offsetJoint(p,v,ny as f64),u,t,nx,nz,1.0);
}
// Linear radiance for illuminated panels and diffusers, independent of the
// high-intensity threshold used by existing incandescent materials.
fn luminous(r:f64,g:f64,b:f64){surfaceMode= -0.25;material(r,g,b,0.0);}
fn radianceSurface(mode:i64)->i64{return above(inv(scale(ext(4,plus(mode,lit(0.25))),100.0)),0.5);}

// Loft two elliptical sections. The vertical drop varies continuously
// around the ring. Different bands can meet at a hard machined edge.
struct LoftRing {y:f64,w:f64,d:f64,drop:f64}
fn section(y:f64,w:f64,d:f64,drop:f64)->LoftRing{
    return LoftRing{y:y,w:w,d:d,drop:drop};
}
fn loftPoint(o:Joint,a:LoftRing,b:LoftRing,r:LoftRing,c:f64,s:f64,wear:f64){
    let tangent=joint(-r.w*s,-2.0*r.drop*s*c,r.d*c);
    let sweep=joint((b.w-a.w)*c,b.y-a.y-(b.drop-a.drop)*s*s,(b.d-a.d)*s);
    let n=unitJoint(jcross(sweep,tangent));
    curved(o.x+r.w*c,o.y+r.y-r.drop*s*s,o.z+r.d*s,n.x,n.y,n.z);
    if wear>0.0{
        let k=(buffered-1)*12;let patches=0.56+0.29*sin(27.1*c+19.3*s+63.0*r.y)+0.15*cos(33.0*s-13.6*c);
        let amount=wear*patches;
        var j:i64=4;while j<7{
            let base=data[..][k+j] as f64;data[k+j]=(base+(0.78-base)*amount) as f32;j+=1;
        }
        data[k+10]=(grain*(1.0-0.31*amount)) as f32;
    }
    if smoothVanes{
        let k=(buffered-1)*12;let u=r.w*c+0.317*r.d*s;let v=r.y-r.drop*s*s+0.619*r.d*s;
        let size=maxf(1.0,maxf(absf(r.w)+0.317*absf(r.d),absf(r.y)+absf(r.drop)+0.619*absf(r.d))*1.02);
        data[k+3]=loftUV(u/size,v/size) as f32;data[k+11]=0.086;
    }
}
fn loftBand(o:Joint,a:LoftRing,b:LoftRing,sides:i64)->LoftRing{
    return finishedBand(o,a,b,sides,0.0);
}
fn finishedBand(o:Joint,a:LoftRing,b:LoftRing,sides:i64,wear:f64)->LoftRing{
    var i:i64=0;var c=1.0;var s=0.0;
    while i<sides{
        i+=1;let angle=6.283185307179586*(i as f64)/(sides as f64);
        var u=cos(angle);var v=sin(angle);if i==sides{u=1.0;v=0.0;}
        loftPoint(o,a,b,a,c,s,0.0);loftPoint(o,a,b,b,c,s,wear);loftPoint(o,a,b,a,u,v,0.0);
        loftPoint(o,a,b,a,u,v,0.0);loftPoint(o,a,b,b,c,s,wear);loftPoint(o,a,b,b,u,v,wear);
        c=u;s=v;
    }
    return b;
}
// One 12-bit fixed coordinate and a fractional ordinate share the
// existing signed position lane. Restore both before interpolation.
fn loftUV(u:f64,v:f64)->f64{
    return -(2.0*(8.0+floor((u+1.0)*2048.0+0.5))+v+1.0);
}

// A clipped rectangular profile with a constant-width inset along every
// side, including the 45-degree corners. Coordinates are local to the deck.
struct DeckProfile {w:f64,d:f64,cut:f64}
fn deckCorner(p:DeckProfile,j:i64,inset:f64,y:f64)->Joint{
    let w=p.w-inset;let d=p.d-inset;
    let cut=p.cut-(2.0-sqrt(2.0))*inset;
    var x=w;var z=d;
    if j%4==0 || j%4==1{x-=cut;}else{z-=cut;}
    if j==0 || j>=5{x= -x;}
    if j<=2 || j==7{z= -z;}
    return joint(x,y,z);
}
fn deckPoint(o:Joint,p:Joint){
    point(o.x+p.x,o.y+p.y,o.z+p.z,p.x,p.z,1.0);
}
fn deckStrip(o:Joint,a:Joint,b:Joint,c:Joint,d:Joint){
    deckPoint(o,a);deckPoint(o,c);deckPoint(o,b);
    deckPoint(o,b);deckPoint(o,c);deckPoint(o,d);
}
fn deckBevel(o:Joint,p:DeckProfile,outer:f64,low:f64,inner:f64,high:f64){
    var j:i64=0;while j<8{
        let k=(j+1)%8;
        deckStrip(o,deckCorner(p,j,outer,low),deckCorner(p,k,outer,low),
            deckCorner(p,j,inner,high),deckCorner(p,k,inner,high));
        j+=1;
    }
}
fn deckLid(o:Joint,p:DeckProfile,inset:f64,y:f64){
    var j:i64=0;while j<8{
        deckPoint(o,joint(0.0,y,0.0));
        deckPoint(o,deckCorner(p,(j+1)%8,inset,y));deckPoint(o,deckCorner(p,j,inset,y));
        j+=1;
    }
}
// Split straight diffusers at the centre, leaving dark expansion joints.
fn deckLights(o:Joint,p:DeckProfile,outer:f64,inner:f64,y:f64){
    var j:i64=0;while j<8{
        let k=(j+1)%8;let a=deckCorner(p,j,outer,y);let c=deckCorner(p,j,inner,y);
        let u=vectorTo(a,deckCorner(p,k,outer,y));let v=vectorTo(c,deckCorner(p,k,inner,y));
        let gap=0.009/jlength(v);
        var parts:i64=1;if j%2==0{parts=2;}
        var i:i64=0;while i<parts{
            let lo=(i as f64)/(parts as f64)+gap;let hi=((i+1) as f64)/(parts as f64)-gap;
            deckStrip(o,offsetJoint(a,u,lo),offsetJoint(a,u,hi),offsetJoint(c,v,lo),offsetJoint(c,v,hi));
            i+=1;
        }
        j+=1;
    }
}

// An ordered stack of closed rings with a single vertex at either pole.
// The rings share normals across both the longitudinal and angular seams.
struct ShellPoint {p:Joint,tint:Joint,n:Joint}
fn shellVertex(v:ShellPoint,texture:f64){
    material(v.tint.x,v.tint.y,v.tint.z,texture);
    curved(v.p.x,v.p.y,v.p.z,v.n.x,v.n.y,v.n.z);
}
fn shellNormal(grid:const ShellPoint[:],sides:i64,rings:i64,k:i64)->Joint{
    let tip=1+rings*sides;let i=(k-1)%sides;let first=k-i;
    let a=first+(i+sides-1)%sides;let b=first+(i+1)%sides;
    var lower=0;var upper=tip;
    if k>sides{lower=k-sides;}if k+sides<tip{upper=k+sides;}
    let sweep=vectorTo(grid[lower].p,grid[upper].p);
    let across=vectorTo(grid[a].p,grid[b].p);
    return unitJoint(jcross(sweep,across));
}
fn closedShell(grid:const ShellPoint[:],sides:i64,rings:i64,texture:f64){
    let tip=1+rings*sides;
    if sides<3 || rings<2 || grid.len<=tip{finish(181);}
    var j:i64=0;while j<rings{
        let first=1+j*sides;var i:i64=0;while i<sides{
            let a=first+i;let b=first+(i+1)%sides;
            if j==0{shellVertex(grid[0],texture);shellVertex(grid[a],texture);shellVertex(grid[b],texture);}
            shellVertex(grid[a],texture);
            if j+1==rings{shellVertex(grid[tip],texture);shellVertex(grid[b],texture);}
            else{
                shellVertex(grid[a+sides],texture);shellVertex(grid[b],texture);
                shellVertex(grid[b],texture);shellVertex(grid[a+sides],texture);shellVertex(grid[b+sides],texture);
            }
            i+=1;
        }
        j+=1;
    }
}
