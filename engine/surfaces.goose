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
