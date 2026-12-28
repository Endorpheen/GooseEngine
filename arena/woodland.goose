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
    bakeHare();
}
fn woodTree(pine:bool,near:bool){
    bindRigid(0);material(0.336,0.246,0.139,-0.28);
    var n:i64=7;if near{n=14;}
    let bend=0.31;if near{
        muscle(joint(0.0,-0.31,0.0),joint(bend,3.54,0.14),0.625,0.41,0.019);
        muscle(joint(bend,3.54,0.14),joint(-0.18,7.36,0.0),0.41,0.271,0.023);
        muscle(joint(-0.18,7.36,0.0),joint(0.0,10.71,-0.02),0.271,0.077,0.013);
        var root:i64=0;while root<6{let a=1.0472*(root as f64);
            muscle(joint(0.0,1.09,0.0),joint(1.73*cos(a),-0.106,1.73*sin(a)),0.211,0.061,0.029);root+=1;}
    }else{revolve(0.0,-0.25,0.0,0.511,0.124,10.87,n);}
    var branches:i64=12;if near{branches=24;}
    var i:i64=0;while i<branches{
        let f=(i as f64)/(branches as f64);let a=2.399963*(i as f64);
        let y=2.96+7.61*f;let c=cos(a);let s=sin(a);
        let h=1.18+0.92*noise(a,f);var r=2.69+1.24*noise(f,a);
        if pine{r=3.46-2.67*f;}
        bindPair(0,1+i%6,1);material(0.376,0.224,0.116,-0.28);
        tube(0.0,y,0.0,r*c,y+h,r*s,0.117-f*0.07,5);
        var j:i64=0;var count:i64=6;if near{count=11;}
        while j<count{
            let u=((j as f64)+1.0)/(count as f64);let angle=a+1.63*sin((j as f64)*2.43);
            let d=0.62+1.071*noise(u,a);let b=0.244+0.28*noise(a,u);
            let px=u*r*c;let pz=u*r*s;let py=y+h*u;
            if near && j%3==0{material(0.327,0.217,0.099,-0.28);tube(px,py,pz,px+0.67*cos(angle),py+0.432,pz+0.67*sin(angle),0.041,4);}
            surfaceMode=0.81;
            if pine{material(0.138,0.344+0.111*b,0.194,0.05);blade(px,py,pz,angle,d*0.74,0.37,0.169,3);}
            else{material(0.217,0.416+0.284*b,0.104,0.094);blade(px,py,pz,angle,d,b*0.76,0.47,3);}
            if near{
                let m=0.39+0.19*sin(u*13.0);
                blade(px,py+0.079,pz,angle+0.67,d*0.82,b*0.421,m,5);
                blade(px,py-0.046,pz,angle-0.69,d*0.78,b*0.37,m*0.82,5);
            }
            surfaceMode=0.0;j+=1;
        }
        i+=1;
    }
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
    natureKind=0;rainSplashes(t);lightningMesh();herdWorld(t);if eyeZ>60.0{particles(t);}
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
