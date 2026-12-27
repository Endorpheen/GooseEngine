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
