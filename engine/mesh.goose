extern fn vkCmdPushConstants(a:i64,b:i64,c:i64,d:i64,e:i64,f:i64);
var matrix:i64=0;
var eyeX:f64=0.0;
var eyeY:f64=2.1;
var eyeZ:f64=-7.4;
var yaw:f64=0.0;
var pitch:f64=0.0;
fn rowAt(index:i64,x:f64,y:f64,z:f64,offset:f64){
    let m=matrix+index*16;
    floatAt(m,x);floatAt(m+4,y);floatAt(m+8,z);
    floatAt(m+12,offset-x*eyeX-y*eyeY-z*eyeZ);
}
fn camera(){
    floatAt(matrix+64,eyeX);floatAt(matrix+68,eyeY);floatAt(matrix+72,eyeZ);
    floatAt(matrix+80,actors[0].x);floatAt(matrix+84,actors[0].y+0.55);floatAt(matrix+88,actors[0].z);floatAt(matrix+92,1.3);
    let c=cos(yaw);let s=sin(yaw);let u=sin(pitch);let v=cos(pitch);
    floatAt(matrix+112,v);floatAt(matrix+116,u);
    let scale=1.48;
    let horizontal=scale*(height as f64)/(width as f64);
    rowAt(0,c*horizontal,0.0,-s*horizontal,0.0);
    rowAt(1,s*u*scale,-v*scale,c*u*scale,0.0);
    rowAt(2,s*v,u,c*v,-0.055);
    rowAt(3,s*v,u,c*v,0.0);
}
var buffered:i64=0;
var staticCount:i64=0;
fn flushMesh(){
    if buffered==0{return;}
    if countV+dynamicBase>650000 {finish(11);}
    memcpy(vertexMap+(countV-buffered+dynamicBase)*48,unsafe_c_bits(unsafe_c_address<c_ptr<f32>>(data[0])) as i64,buffered*48);
    buffered=0;
}
var red:f64=1.0;
var green:f64=1.0;
var blue:f64=1.0;
var surfaceMode:f64=0.0;
var grain:f64=0.0;
var density:f64=18.0;
fn material(r:f64,g:f64,b:f64,texture:f64){red=r;green=g;blue=b;grain=texture;}
var localMesh:bool=false;
var localX:f64=0.0;var localY:f64=0.0;var localZ:f64=0.0;
var syaw:f64=0.0;var cyaw:f64=1.0;var cpitch:f64=1.0;var spitch:f64=0.0;
fn point(x:f64,y:f64,z:f64,u:f64,v:f64,light:f64){
    let i=buffered*12;
    data[i]=x as f32;data[i+1]=y as f32;data[i+2]=z as f32;data[i+3]=1.0;
    if localMesh{
        let lx=x+localX-z*0.16;let ly=y+localY+z*0.074;let lz=z+localZ;
        let horizontal=lz*cpitch-ly*spitch;
        data[i]=(eyeX+lx*cyaw+horizontal*syaw) as f32;
        data[i+1]=(eyeY+ly*cpitch+lz*spitch) as f32;
        data[i+2]=(eyeZ-lx*syaw+horizontal*cyaw) as f32;
    }
    data[i+4]=(red*light) as f32;data[i+5]=(green*light) as f32;data[i+6]=(blue*light) as f32;data[i+7]=1.0;
    data[i+8]=(u*density) as f32;data[i+9]=(v*density) as f32;data[i+10]=grain as f32;
    data[i+11]=surfaceMode as f32;
    buffered+=1;countV+=1;
    if buffered==4096 {flushMesh();}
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
// Ellipsoid with sloped axis, faceted normals and optional taper.
fn oval(x:f64,y:f64,z:f64,w:f64,h:f64,d:f64,lean:f64,taper:f64,n:i64){
    var j:i64=0;
    var rings:i64=5;if n>=13{rings=11;}
    while j<rings {
        let step=3.141592654/(rings as f64);let p=(j as f64)*step-1.570796327;let q=p+step;
        let s=sin(p);let t=sin(q);let r=cos(p)*(1.0-s*taper);let k=cos(q)*(1.0-t*taper);
        let low=y+h*s;let high=y+h*t;
        var i:i64=0;
        while i<n {
            let a=6.283185307*(i as f64)/(n as f64);let b=6.283185307*((i+1) as f64)/(n as f64);
            let u=w*cos(a);let v=d*sin(a);let g=w*cos(b);let f=d*sin(b);
            let ax=x+r*u+lean*s;let az=z+r*v;let bx=x+r*g+lean*s;let bz=z+r*f;
            let cx=x+k*u+lean*t;let cz=z+k*v;let dx=x+k*g+lean*t;let dz=z+k*f;
            meshTriangle(ax,low,az,cx,high,cz,bx,low,bz);
            meshTriangle(bx,low,bz,cx,high,cz,dx,high,dz);
            i+=1;
        }
        j+=1;
    }
}
// Ring extrusion along the local forward axis.
fn sleeve(x:f64,y:f64,z:f64,r:f64,endRadius:f64,length:f64,n:i64){
    var i:i64=0;
    while i<n{
        let a=((i as f64)+0.5)*6.283185307/(n as f64);
        let b=a+6.283185307/(n as f64);
        let s=sin(a);let c=cos(a);let u=sin(b);let v=cos(b);
        meshTriangle(x+r*c,y+r*s,z,x+endRadius*c,y+endRadius*s,z+length,x+r*v,y+r*u,z);
        meshTriangle(x+r*v,y+r*u,z,x+endRadius*c,y+endRadius*s,z+length,x+endRadius*v,y+endRadius*u,z+length);
        i+=1;
    }
}
