// Fixed rest-space tufts are skinned and bent before the acceleration build.
// Each tuft follows the local ellipsoid normal and the grooming direction.
fn coat(x:f64,y:f64,z:f64,w:f64,h:f64,d:f64,lean:f64,taper:f64,n:i64,clumps:i64,len:f64){
    material(0.483,0.374,0.306,-0.746);
    oval(x,y,z,w,h,d,lean,taper,n);
    surfaceMode=0.691;
    var i:i64=0;while i<clumps{
        let f=((i as f64)+0.5)/(clumps as f64);let v=2.0*f-1.0;let a=(i as f64)*2.399963;
        let c=cos(a);let s=sin(a);let u=sqrt(1.0-v*v);
        let r=u*(1.0-v*taper);
        let p=joint(x+lean*v+w*c*r,y+v*h,z+s*d*r);
        let normal=unitJoint(joint(c*u/w,(v-lean*c*u/w)/h,s*u/d));
        let drift=0.173*sin(7.0*p.x+4.0*p.z)+0.029*sin(a*7.9);
        let axis=unitJoint(joint(normal.x+drift,normal.y-0.98,normal.z+0.71));
        let tuft=offsetJoint(p,axis,len*(0.32+noise(a,v)*0.46));
        let strand=0.0097*sqrt(w*d);let l=0.389+0.176*noise(v,a)+0.074*v;
        let bx=strand*s;let bz=strand*c;
        let mid=offsetJoint(offsetJoint(p,vectorTo(p,tuft),0.53),normal,0.082*len);
        fiberPoint(p,bx,bz,normal,l,0.0);fiberPoint(p,-bx,-bz,normal,l,0.0);
        if i%4==0{
            fiberPoint(mid,bx*0.62,bz*0.62,normal,l,0.5);fiberPoint(mid,bx*0.62,bz*0.62,normal,l,0.5);
            fiberPoint(p,-bx,-bz,normal,l,0.0);fiberPoint(mid,-bx*0.62,-bz*0.62,normal,l,0.5);
            fiberPoint(mid,bx*0.62,bz*0.62,normal,l,0.5);fiberPoint(mid,-bx*0.62,-bz*0.62,normal,l,0.5);
        }
        fiberPoint(tuft,0.0,0.0,normal,l,1.0);
        i+=1;
    }
    standardSurface();
}
fn furScatter(u:i64,v:i64,nv:i64,key:i64,shadow:i64,base:i64,warm:f64)->i64{
    let direction=plus(scale(u,14.4),scale(sq(v),2.3));
    let strands=plus(lit(0.96),scale(ext(13,direction),0.17));
    let fringe=scale(mulf(sq(inv(nv)),sat(v)),0.113*warm);
    return plus(mulf(mulf(base,strands),plus(lit(0.35),scale(mulf(key,shadow),1.41))),fringe);
}
fn fiberPoint(p:Joint,dx:f64,dz:f64,n:Joint,l:f64,f:f64){
    let shift=l*(0.89+0.29*f);
    material(shift,shift*0.791,shift*0.608,-0.774-f*0.042);
    curved(p.x+dx,p.y,p.z-dz,n.x+dx*4.0,n.y-0.061*f,n.z+0.094*f-dz*4.0);
}
