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
    beginRest(17);woodTree(false,false,false);endRest(17);
    beginRest(18);woodTree(true,false,false);endRest(18);
    beginRest(19);woodTree(false,true,false);endRest(19);
    beginRest(20);woodTree(true,true,false);endRest(20);
    beginRest(24);woodTree(false,false,true);endRest(24);
    beginRest(25);woodTree(true,false,true);endRest(25);
    beginRest(26);woodTree(false,true,true);endRest(26);
    beginRest(27);woodTree(true,true,true);endRest(27);
    beginRest(22);brush();endRest(22);
    beginRest(23);meadowPatch();endRest(23);
    bakeHare();
}
fn forestWorld(t:f64){
    visibleTrees=0;if !outdoorsVisible() || !skinReady{return;}
    let tileX=floor(eyeX/32.0) as i64;let tileZ=floor((eyeZ-60.0)/32.0) as i64;
    natureKind=1;
    var firstRow=tileZ-3;if firstRow<0{firstRow=0;}
    beginTerrain(((tileX-3) as f64)*32.0,60.0+(firstRow as f64)*32.0,7,tileZ+4-firstRow,24,32.0);
    var j=tileZ-3;while j<=tileZ+3{
        var i=tileX-3;while i<=tileX+3{
            if j>=0{
                worldRoot((i as f64)*32.0,0.0,60.0+(j as f64)*32.0,1.0,0.0);packTracks((i as f64)*32.0+16.0,76.0+(j as f64)*32.0);queueSkin(16,17,0.0);
            }
            i+=1;
        }
        j+=1;
    }
    endTerrain();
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
            if noise(p.x+5.23,p.z-3.1)<0.48{model+=7;}
            let gust=gustAt(p.x,p.z,t);let a=noise(p.z+1.6,p.x)*6.283185307;
            worldRoot(p.x,p.y,p.z,cos(a),sin(a));
            let growth=0.71+0.49*noise(p.z,p.x);
            poseJoint(0,0,joint(0.0,0.0,0.0),joint(0.0,0.0,0.0),gust*0.014,0.0,0.027*sin(a),growth,growth*1.18);
            var k:i64=0;while k<6{
                let b=(k as f64)*1.037+a;
                let spread=0.88+0.24*noise(p.z,b);
                poseJoint(k+1,0,joint(0.0,5.81,0.0),joint(0.0,0.0,0.0),gust*0.129*cos(b),0.062*sin(t+b)+0.26*sin(4.0*b+a),gust*0.146*sin(b),spread,1.0);
                k+=1;
            }
            queueSkin(model,7,0.0);visibleTrees+=1;
            if r<676.0{
                let x=p.x+2.69*cos(a);let z=p.z+2.69*sin(a);natureKind=5;
                worldRoot(x,0.0,z,cos(a),sin(a));
                poseJoint(1,0,joint(0.0,0.0,0.0),joint(gust*0.11,0.0,gust*0.052),0.0,0.0,0.0,1.0,1.0);queueSkin(22,2,1.0);
            }
        }
        j+=1;
    }
    meadowWorld(t);natureKind=0;herdWorld(t);rainSplashes(t);lightningMesh();if eyeZ>60.0{particles(t);}
}
fn brush(){
    var i:i64=0;while i<8{
        let f=i as f64;let a=f*2.399963;let radius=0.37+1.89*noise(f,4.7);
        let x=radius*sin(a);let z=radius*cos(a);
        bindRigid(0);material(0.281,0.321,0.173,0.187);
        if i%2==0{oval(x,0.072,z,0.412,0.278,0.384,0.113,0.27,6);}
        bindPair(0,1,1);surfaceMode=0.81;
        var j:i64=0;while j<9{
            let u=a+2.399963*(j as f64);let age=(j as f64)/9.0;
            let vigor=0.62+0.55*noise(f,u);let span=vigor*(0.23+0.73*age);
            let w=(0.047+0.069*noise(u,f))*vigor;let c=cos(u);let s=sin(u);
            let lift=vigor*(0.72-0.63*age);let arch=vigor*(0.12+0.18*age);
            material(0.133+0.08*age,0.28+0.17*vigor,0.073+0.059*age,0.128);
            let profile=BladeProfile{root:joint(x,-0.028,z),along:joint(c*span,lift,s*span),across:joint(-w*s,0.0,w*c),arch:arch,twist:w*sin(3.0*u)};
            foldedBlade(profile,6);j+=1;
        }
        surfaceMode=0.0;i+=1;
    }
}
// Sweep a fluted stem with a continuous centre line and a widening root collar.
fn axisAt(h:f64,pine:bool)->Joint{
    var curve=0.36;if pine{curve=0.135;}
    return joint(curve*sin(h*0.68),h,curve*0.58*sin(h*0.96));
}
fn stemSurface(h:f64,a:f64,pine:bool)->Joint{
    let p=axisAt(h,pine);let base=1.0/(1.0+2.7*h*h);
    let spiral=a+0.041*sin(h*1.17)+0.029*h;
    let rib=sin(spiral*7.0)+0.41*sin(a*13.0-h*0.46);
    let lobe=0.5+0.5*cos(5.0*spiral+0.71*sin(a*3.0));
    let r=(0.51-0.041*h)*(1.0+rib*0.062)+base*(0.153+0.354*lobe*lobe+0.074*rib);
    return joint(p.x+r*cos(a),h,p.z+r*sin(a));
}
fn stemVertex(h:f64,a:f64,pine:bool){
    let p=stemSurface(h,a,pine);
    let up=vectorTo(stemSurface(h-0.035,a,pine),stemSurface(h+0.035,a,pine));
    let around=vectorTo(stemSurface(h,a-0.087,pine),stemSurface(h,a+0.087,pine));
    let n=unitJoint(jcross(up,around));
    barkVertex(p,n,a/6.283185307,h);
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
// The GPU places each blade on the same terrain function as the ground tiles.
fn meadowPatch(){
    var i:i64=0;while i<79{
        let f=i as f64;let a=f*2.399963;let x=4.0*noise(f,12.0)-2.0;let z=4.0*noise(f,8.0)-2.0;
        let h=0.11+0.29*noise(z,x);
        bindPair(0,1,4);surfaceMode=0.81;
        var j:i64=0;while j<13{
            let u=a+2.4*(j as f64);let c=cos(u);let s=sin(u);
            let d=0.033+noise(u,x)*0.103;let w=0.005+0.008*noise(x,u);
            let length=h*(0.47+noise(z,u)*0.53);
            material(0.307+h*0.32,0.38+0.24*noise(u,z),0.078,0.128);
            let root=joint(x+d*c,-0.018,z+d*s);
            let side=joint(-s*w,0.0,c*w);
            if j>=9{
                let foot=joint(x+0.23*cos(a)+d*c,-0.015,z+0.23*sin(a)+d*s);
                material(0.181+0.17*d,0.315+0.19*noise(f,u),0.087,0.128);
                point(foot.x+side.x,foot.y,foot.z+side.z,-1.0,0.0,0.43);
                point(foot.x-side.x,foot.y,foot.z-side.z,1.0,0.0,0.43);
                point(foot.x+d*c,length*0.65,foot.z+d*s,0.0,1.0,0.91);
                j+=1;continue;
            }
            if j<3{
                grassRibbon(root,side,joint(1.47*d*c,length,1.47*d*s));
            }else{
                point(root.x+side.x,root.y,root.z+side.z,-1.0,0.0,0.47);
                point(root.x-side.x,root.y,root.z-side.z,1.0,0.0,0.47);
                point(x+2.31*d*c,length*0.77,z+2.31*d*s,0.0,1.0,1.0);
            }
            j+=1;
        }
        surfaceMode=0.0;bindRigid(0);
        material(0.43+0.19*sin(a),0.231+0.11*cos(a),0.077,0.137);
        let litter=0.108+0.123*noise(a,6.51);
        leaflet(x-0.18*sin(a),0.021,z+0.18*cos(a),a,litter,litter*0.32,litter*0.11);
        if i%3==0{
            material(0.355+0.121*cos(a),0.182,0.054,0.137);
            leaflet(x-0.24*sin(a),0.034,z+0.24*cos(a),a+1.37,litter*0.77,litter*0.21,0.017);
        }
        i+=1;
    }
    bindPair(0,1,4);surfaceMode=0.81;i=0;while i<7{
        let a=2.4*(i as f64);material(0.171,0.419+0.085*cos(a),0.091,0.096);
        fernFrond(a,0.56+0.31*noise(a,4.0),0.21+0.27*noise(a,1.8));i+=1;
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
            poseJoint(1,0,joint(0.0,0.0,0.0),joint(gust*0.077,0.0,gust*0.049),0.0,0.0,0.0,1.0,0.61+noise(z,x)*0.57);
            queueSkin(23,2,0.0);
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

// A branch has one continuous section through its elbow. Each fork carries
// an alternating spray of leaves or a radial fan of tapered needle clusters.
fn spraySide(i:i64)->f64{if i%2==0{return -1.0;}return 1.0;}
fn woodTree(pine:bool,near:bool,alternate:bool){
    bindRigid(0);material(0.39,0.294,0.218,-0.28);
    if alternate{material(0.461,0.367,0.293,-0.28);}
    stem(pine,near);
    var branches:i64=12;var sprays:i64=6;var sides:i64=4;
    if near{branches=24;sprays=10;sides=5;}
    var seed=0.0;if alternate{seed=5.781;}
    var i:i64=0;while i<branches{
        let f=(i as f64)/(branches as f64);
        let a=2.399963*(24.0*f)+seed+0.56*noise(f,seed+7.13);
        let y=2.67+7.61*f+0.32*noise(seed,f);
        let c=cos(a);let s=sin(a);let base=axisAt(y,pine);
        var h=1.14+1.45*noise(a,f);var r=2.36+1.63*noise(f,a);
        if alternate{h+=0.71;r*=0.71+0.58*sin(f*3.14);}
        if pine{
            r=3.98-3.13*f;h=0.76*f+0.49*noise(a,f)-0.44;
            if alternate{r*=0.86;h+=0.48;}
        }else{r*=1.0-0.44*f*f*f;}
        bindPair(0,1+((24.0*f) as i64)%6,7);material(0.376,0.254,0.166,-0.28);
        let bow=0.62*sin(a*3.07);
        let mid=joint(base.x+r*c*0.52-s*bow,y+h*0.37-0.18,base.z+r*s*0.52+c*bow);
        let tip=joint(base.x+r*c,y+h,base.z+r*s);
        let radius=0.153-0.095*f;
        skinChain(data[..0],-1,Chain{root:base,hinge:mid,tip:tip},radius,radius*0.59,0.016,0.0,0.0,1,sides);
        var j:i64=0;while j<sprays{
            let u=0.17+0.83*((j as f64)+1.0)/(sprays as f64);
            let angle=a+spraySide(j)*(0.42+0.89*noise(a,u));
            var p=offsetJoint(base,vectorTo(base,mid),2.0*u);
            if u>0.5{p=offsetJoint(mid,vectorTo(mid,tip),2.0*u-1.0);}
            let d=0.69+0.72*noise(u,a);var b=0.31+0.58*noise(a,u);
            if pine{b=0.28*sin(a+u*5.31);}
            let twig=joint(d*cos(angle),b,d*sin(angle));
            if near{
                material(0.327,0.217,0.099,-0.28);
                let end=offsetJoint(p,twig,1.0);
                tube(p.x,p.y,p.z,end.x,end.y,end.z,0.021,3);
            }
            surfaceMode=0.81;
            if pine{coniferSpray(p,twig,angle,near,alternate);}
            else{broadSpray(p,twig,angle,near,alternate);}
            surfaceMode=0.0;j+=1;
        }
        i+=1;
    }
}
fn broadSpray(p:Joint,twig:Joint,a:f64,near:bool,alternate:bool){
    var count:i64=3;if near{count=9;}
    var i:i64=0;while i<count{
        let f=(i as f64)/(count as f64);let v=noise(a,f);
        var q=p;var span=1.27+0.45*v;
        if near{q=offsetJoint(p,twig,0.16+0.84*(f+1.0/9.0));span=0.37+0.31*v;}
        let angle=a+spraySide(i)*(0.33+1.26*noise(f,a+4.0));
        let c=cos(angle);let s=sin(angle);let tilt=0.56*sin(17.0*f+a);
        var width=span*0.286;if alternate{width=span*0.195;}
        let side=joint(-s*width,tilt*width,c*width);
        let along=joint(c*span,span*(noise(a,7.0+f)*0.84-0.43),s*span);
        let tip=offsetJoint(q,along,1.0);
        let ridge=offsetJoint(offsetJoint(q,along,0.46),joint(0.0,1.0,0.0),0.106*span);
        let shoulder=offsetJoint(ridge,joint(0.0,1.0,0.0),-0.044*span);
        let hue=noise(a+f,0.67);material(0.147+0.162*hue,0.327+0.265*hue,0.078+0.071*v,0.094);
        if alternate{material(0.194+0.17*hue,0.396+0.257*hue,0.123+0.051*v,0.094);}
        beginGrowth(q.x,q.z);
        var sign:f64= -1.0;while sign<=1.0{
            let edge=offsetJoint(shoulder,side,sign);
            point(q.x,q.y,q.z,0.0,0.0,0.62);
            if near{
                let foot=offsetJoint(offsetJoint(q,along,0.184),side,0.68*sign);
                point(foot.x,foot.y+0.02*span,foot.z,sign,0.184,0.78);
                point(ridge.x,ridge.y,ridge.z,0.0,0.46,1.0);
                point(foot.x,foot.y+0.02*span,foot.z,sign,0.184,0.78);
            }
            point(edge.x,edge.y,edge.z,sign,0.46,0.91);
            point(ridge.x,ridge.y,ridge.z,0.0,0.46,1.0);
            point(ridge.x,ridge.y,ridge.z,0.0,0.46,1.0);
            point(edge.x,edge.y,edge.z,sign,0.46,0.91);
            if near{
                let end=offsetJoint(offsetJoint(q,along,0.765),side,0.63*sign);
                let lift=span*(0.042+0.054*sign*tilt);
                point(end.x,end.y+lift,end.z,sign,0.765,0.88);
                point(ridge.x,ridge.y,ridge.z,0.0,0.46,1.0);
                point(end.x,end.y+lift,end.z,sign,0.765,0.88);
            }
            point(tip.x,tip.y,tip.z,0.0,1.0,0.95);
            sign+=2.0;
        }
        endGrowth();i+=1;
    }
}
fn coniferSpray(p:Joint,twig:Joint,a:f64,near:bool,alternate:bool){
    var count:i64=12;if near{count=9;}
    var i:i64=0;while i<count{
        let f=(i as f64)/(count as f64);let v=noise(a+1.6,f);
        var q=p;var span=1.22+0.56*v;
        if near{q=offsetJoint(p,twig,f);span=0.29+0.39*v;}
        let angle=a+spraySide(i)*(0.24+1.29*noise(f,a));
        let c=cos(angle);let s=sin(angle);let w=span*(0.092+0.066*v);
        var rise=span*(0.65*noise(a,f)-0.54);if alternate{rise+=span*0.39;}
        material(0.093+0.066*v,0.252+0.176*v,0.134+0.062*v,0.051);
        if near{
            let shoot=joint(span*c,rise,span*s);
            point(q.x-s*0.014,q.y-0.007,q.z+c*0.014,-1.0,0.0,0.59);
            point(q.x+s*0.014,q.y+0.007,q.z-c*0.014,1.0,0.0,0.59);
            point(q.x+shoot.x,q.y+shoot.y,q.z+shoot.z,0.0,1.0,0.82);
            let cross=joint(-s,0.0,c);
            let axis=unitJoint(shoot);
            let up=jcross(cross,axis);
            var j:i64=0;while j<12{
                let u=(j as f64)/12.0;let seed=noise(angle,u);
                let root=offsetJoint(q,shoot,u+0.049*seed);
                let phi=angle+u*28.79956+0.36*seed;
                let radial=joint(cross.x*cos(phi),0.0,cross.z*cos(phi));
                let outward=offsetJoint(radial,up,sin(phi)*0.69);
                let reach=offsetJoint(root,axis,0.078+0.077*noise(u,a));
                let end=offsetJoint(reach,outward,(0.086+0.105*seed)*(1.0-0.57*u));
                let edge=unitJoint(jcross(axis,outward));let spread=0.005+0.005*seed;
                let left=offsetJoint(root,edge,-spread);let right=offsetJoint(root,edge,spread);
                point(left.x,left.y,left.z,-1.0,0.0,0.54);
                point(right.x,right.y,right.z,1.0,0.0,0.54);
                point(end.x,end.y,end.z,0.0,1.0,0.86+0.21*seed);
                j+=1;
            }
            i+=1;continue;
        }
        point(q.x-s*w,q.y-w*0.27,q.z+c*w,-1.0,0.0,0.62);
        point(q.x+s*w,q.y+w*0.27,q.z-c*w,1.0,0.0,0.62);
        point(q.x+span*c,q.y+rise,q.z+span*s,0.0,1.0,1.0);
        i+=1;
    }
}
