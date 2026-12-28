var visibleTrees:i64=0;
fn bakeForest(){
    beginRest(16);bindRigid(0);material(0.38,0.435,0.218,0.134);
    var j:i64=0;while j<24{
        var i:i64=0;while i<24{
            let x=(i as f64)*(32.0/24.0);let z=(j as f64)*(32.0/24.0);
            face(x,0.0,z,32.0/24.0,0.0,0.0,0.0,0.0,32.0/24.0,0.93);i+=1;
        }
        j+=1;
    }
    endRest(16);
    beginRest(17);woodTree(false,false);endRest(17);
    beginRest(18);woodTree(true,false);endRest(18);
    beginRest(19);woodTree(false,true);endRest(19);
    beginRest(20);woodTree(true,true);endRest(20);
    beginRest(22);brush();endRest(22);
    beginRest(23);meadowPatch();endRest(23);
    bakeHare();
}
fn forestWorld(t:f64){
    visibleTrees=0;if !outdoorsVisible() || !skinReady{return;}
    let tileX=floor(eyeX/32.0) as i64;let tileZ=floor((eyeZ-60.0)/32.0) as i64;
    natureKind=1;
    var j=tileZ-3;while j<=tileZ+3{
        var i=tileX-3;while i<=tileX+3{
            if j>=0{
                worldRoot((i as f64)*32.0,0.0,60.0+(j as f64)*32.0,1.0,0.0);packTracks((i as f64)*32.0+16.0,76.0+(j as f64)*32.0);queueSkin(16,17,0.0);
            }
            i+=1;
        }
        j+=1;
    }
    let cx=floor(eyeX/9.0) as i64;let cz=floor(eyeZ/9.0) as i64;
    j=cz-9;while j<=cz+9{
        var i=cx-9;while i<=cx+9{
            let p=plantPosition(i,j);i+=1;
            let dx=p.x-eyeX;let dz=p.z-eyeZ;let r=dx*dx+dz*dz;
            if r>6561.0 || openTrail(p.x,p.z){continue;}
            if eyeZ<60.0 && absf(eyeX+dx*(60.0-eyeZ)/maxf(0.1,dz)-64.0)>5.0{continue;}
            let key=noise(p.x,p.z);let pine=key<0.39;
            natureKind=2;var model:i64=17;if pine{model=18;natureKind=3;}
            if r<241.0{model+=2;}
            let gust=gustAt(p.x,p.z,t);let a=key*6.283185307;
            worldRoot(p.x,p.y,p.z,cos(a),sin(a));
            let growth=0.71+0.49*noise(p.z,p.x);
            poseJoint(0,0,joint(0.0,0.0,0.0),joint(0.0,0.0,0.0),gust*0.014,0.0,0.027*sin(a),growth,growth*1.18);
            var k:i64=0;while k<6{
                let b=(k as f64)*1.037;
                var scale=1.0;if !pine{scale=0.29+0.71*leafMass;}
                poseJoint(k+1,0,joint(0.0,5.81,0.0),joint(0.0,0.0,0.0),gust*0.129*cos(b),0.062*sin(t+b),gust*0.146*sin(b),scale,1.0);
                k+=1;
            }
            queueSkin(model,7,0.0);visibleTrees+=1;
            if r<676.0{
                let x=p.x+2.69*cos(a);let z=p.z+2.69*sin(a);natureKind=2;
                worldRoot(x,groundHeight(x,z),z,cos(a),sin(a));
                bendJoint(1,0,joint(0.0,0.0,0.0),gust*0.16,0.0,gust*0.32);queueSkin(22,2,0.0);
            }
        }
        j+=1;
    }
    meadowWorld(t);natureKind=0;herdWorld(t);rainSplashes(t);lightningMesh();if eyeZ>60.0{particles(t);}
}
fn brush(){
    var i:i64=0;while i<14{
        let f=i as f64;let a=f*2.399963;let x=2.16*sin(a);let z=1.92*cos(a);
        bindRigid(0);material(0.281,0.321,0.173,0.187);
        if i%4==0{oval(x,0.072,z,0.412,0.278,0.384,0.113,0.27,6);}
        var j:i64=0;while j<9{
            let u=a+0.698132*(j as f64);
            let d=0.36+noise(f,u)*0.82;
            bindPair(0,1,1);surfaceMode=0.81;material(0.196,0.381+0.157*sin(u),0.072,0.128);
            blade(x,0.012,z,u,d,0.076+0.062*noise(u,f),0.28+d*0.29,3);j+=1;
        }
        surfaceMode=0.0;i+=1;
    }
}
// Sweep a fluted stem with a continuous centre line and a widening root collar.
fn axisAt(h:f64,pine:bool)->Joint{
    var curve=0.36;if pine{curve=0.135;}
    return joint(curve*sin(h*0.68),h,curve*0.58*sin(h*0.96));
}
fn stemVertex(h:f64,a:f64,pine:bool){
    let p=axisAt(h,pine);let base=1.0/(1.0+2.7*h*h);
    let rib=sin(a*7.0+0.35*sin(h))+0.41*sin(a*13.0-h*0.46);
    let r=(0.51-0.041*h)*(1.0+rib*0.062)+base*(0.283+0.117*rib);
    let c=cos(a);let s=sin(a);
    curved(p.x+r*c,h,p.z+r*s,c,0.043+base*0.38,s);
}
fn stem(pine:bool,near:bool){
    var sides:i64=9;var rings:i64=6;if near{sides=36;rings=23;}
    var i:i64=0;while i<rings{
        let u=(i as f64)/(rings as f64);let v=((i+1) as f64)/(rings as f64);
        let y= -0.47+11.31*u*u;let h= -0.47+11.31*v*v;
        var j:i64=0;while j<sides{
            let a=6.283185307*(j as f64)/(sides as f64);let b=6.283185307*((j+1) as f64)/(sides as f64);
            stemVertex(y,a,pine);stemVertex(h,a,pine);stemVertex(y,b,pine);
            stemVertex(y,b,pine);stemVertex(h,a,pine);stemVertex(h,b,pine);
            j+=1;
        }
        i+=1;
    }
    if !near{return;}
    i=0;while i<8{
        let a=2.399963*(i as f64);let b=a+0.46*sin(a*3.0);
        let elbow=joint(0.84*cos(a),0.17,0.84*sin(a));
        muscle(axisAt(0.86+noise(a,6.0),pine),elbow,0.264,0.158,0.029);
        muscle(elbow,joint(1.94*cos(b),-0.32,1.94*sin(b)),0.158,0.037,0.013);
        i+=1;
    }
}
fn woodTree(pine:bool,near:bool){
    bindRigid(0);material(0.39,0.294,0.218,-0.28);stem(pine,near);
    var branches:i64=12;var sprays:i64=6;if near{branches=24;sprays=10;}
    var i:i64=0;while i<branches{
        let f=(i as f64)/(branches as f64);let a=2.399963*(i as f64);
        let y=2.68+7.61*f;let c=cos(a);let s=sin(a);let base=axisAt(y,pine);
        var h=1.18+0.92*noise(a,f);var r=2.69+1.24*noise(f,a);
        if pine{r=3.76-2.67*f;h=0.28+0.6*noise(a,f);}
        bindPair(0,1+i%6,7);material(0.376,0.254,0.166,-0.28);
        let mid=joint(base.x+r*c*0.52-s*0.26,y+h*0.31,base.z+r*s*0.52+c*0.26);
        let tip=joint(base.x+r*c,y+h,base.z+r*s);
        tube(base.x,y,base.z,mid.x,mid.y,mid.z,0.132-f*0.089,5);
        tube(mid.x,mid.y,mid.z,tip.x,tip.y,tip.z,0.071-f*0.042,4);
        var j:i64=0;while j<sprays{
            let u=((j as f64)+1.0)/(sprays as f64);let angle=a+1.24*sin((j as f64)*2.43);
            var p=offsetJoint(base,vectorTo(base,mid),2.0*u);
            if u>0.5{p=offsetJoint(mid,vectorTo(mid,tip),2.0*u-1.0);}
            let d=0.56+0.59*noise(u,a);let b=0.244+0.28*noise(a,u);
            if near{
                material(0.327,0.217,0.099,-0.28);
                tube(p.x,p.y,p.z,p.x+d*cos(angle),p.y+b,p.z+d*sin(angle),0.027,3);
            }
            surfaceMode=0.81;
            var leaves:i64=2;if near{leaves=6;}
            var k:i64=0;while k<leaves{
                let q=(k as f64)/(leaves as f64);let v=noise(a+q,u);
                var extent=1.44+0.29*v;var spread=0.0;
                if near{extent=0.61+0.37*v;spread=q;}
                let az=angle+cos(3.14*(k as f64))*(0.39+0.87*v);
                var w=extent*0.316;if near{w=extent*0.241;}
                material(0.178+0.14*v,0.341+0.29*v,0.084+0.036*v,0.094);
                if pine{w*=0.74;material(0.117,0.291+0.16*v,0.154,0.05);}
                leaflet(p.x+spread*d*cos(angle),p.y+b*spread,p.z+spread*d*sin(angle),az,extent,w,extent*(0.12+0.21*v));
                k+=1;
            }
            surfaceMode=0.0;j+=1;
        }
        i+=1;
    }
}
// The GPU places each blade on the same terrain function as the ground tiles.
fn meadowPatch(){
    var i:i64=0;while i<79{
        let f=i as f64;let a=f*2.399963;let x=4.0*noise(f,12.0)-2.0;let z=4.0*noise(f,8.0)-2.0;
        let h=0.11+0.29*noise(z,x);
        bindPair(0,17,4);surfaceMode=0.81;
        var j:i64=0;while j<9{
            let u=a+2.4*(j as f64);let c=cos(u);let s=sin(u);
            let d=0.033+noise(u,x)*0.103;let w=0.012+0.014*noise(x,u);
            material(0.307+h*0.32,0.38+0.24*noise(u,z),0.078,0.128);
            point(x+d*c-w*s,-0.052,z+d*s+w*c,-1.0,0.0,0.47);
            point(x+d*c+w*s,-0.052,z+d*s-w*c,1.0,0.0,0.47);
            point(x+2.31*d*c,h*(0.47+noise(z,u)*0.53),z+2.31*d*s,0.0,1.0,1.0);j+=1;
        }
        surfaceMode=0.0;bindRigid(0);
        material(0.43+0.19*sin(a),0.231+0.11*cos(a),0.077,0.137);
        leaflet(x,0.026,z,a,0.172,0.047,0.022);
        i+=1;
    }
    bindPair(0,17,4);surfaceMode=0.81;i=0;while i<7{
        let a=2.4*(i as f64);let c=cos(a);let s=sin(a);
        material(0.171,0.419+0.085*c,0.091,0.096);
        var j:i64=0;while j<11{
            let f=(j as f64)/11.0;let u=f+1.0/11.0;
            let x=f*0.71*c;let z=f*0.71*s;let y=f*(1.46-1.11*f);
            let q=u*(1.46-1.11*u);
            meshTriangle(x-s*0.014,y-0.01,z+c*0.014,x+s*0.014,y-0.01,z-c*0.014,u*0.71*c,q,u*0.71*s);
            if j>1{
                let d=0.212*(1.16-f);let b=0.48*d;
                meshTriangle(x,y,z,x+c*0.056,q,z+s*0.056,x-s*d+c*b,y+0.031,z+c*d+s*b);
                meshTriangle(x,y,z,x+c*0.056,q,z+s*0.056,x+s*d+c*b,y+0.031,z-c*d+s*b);
            }
            j+=1;
        }
        i+=1;
    }
    surfaceMode=0.0;
}
fn meadowWorld(t:f64){
    natureKind=5;
    let cx=floor(eyeX*0.25) as i64;let cz=floor(eyeZ*0.25) as i64;
    var j=cz-4;while j<=cz+4{
        var i=cx-4;while i<=cx+4{
            let x=4.0*(i as f64)+2.0;let z=4.0*(j as f64)+2.0;i+=1;
            let dx=x-eyeX;let dz=z-eyeZ;
            if z<62.0 || dx*dx+dz*dz>246.0{continue;}
            let a=noise(x,z)*6.283185307;let gust=gustAt(x,z,t);
            worldRoot(x,0.0,z,cos(a),sin(a));
            packTracks(x,z);poseJoint(17,0,joint(0.0,0.0,0.0),joint(gust*0.077,0.0,gust*0.049),0.0,0.0,0.0,1.0,0.61+noise(z,x)*0.57);
            queueSkin(23,18,0.0);
        }
        j+=1;
    }
}
// A folded lamina, with shared tips instead of zero-area end quads.
fn leaflet(x:f64,y:f64,z:f64,a:f64,len:f64,r:f64,arch:f64){
    var s:f64= -1.0;while s<=1.0{
        bladePoint(x,y,z,a,len,r,arch,0.0,0.0);
        bladePoint(x,y,z,a,len,r,arch,0.46,s);
        bladePoint(x,y,z,a,len,r,arch,0.53,0.0);
        bladePoint(x,y,z,a,len,r,arch,0.46,s);
        bladePoint(x,y,z,a,len,r,arch,0.83,s*0.67);
        bladePoint(x,y,z,a,len,r,arch,0.53,0.0);
        bladePoint(x,y,z,a,len,r,arch,0.83,s*0.67);
        bladePoint(x,y,z,a,len,r,arch,1.0,0.0);
        bladePoint(x,y,z,a,len,r,arch,0.53,0.0);s+=2.0;
    }
}
