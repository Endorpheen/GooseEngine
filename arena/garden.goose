// North conservatory. Paths remain continuous with the tiled pool deck.
fn garden(){
    material(0.35,0.43,0.31,0.146);solidBox(64.0,-0.41,40.0,40.0,0.82,40.0);
    solid(44.0,4.0,40.0,0.38,8.0,40.0);solid(84.0,4.0,40.0,0.38,8.0,40.0);
    solidBox(52.4,4.0,60.0,16.8,8.0,0.46);solidBox(75.6,4.0,60.0,16.8,8.0,0.46);solidBox(64.0,7.36,60.0,6.4,1.28,0.46);
    var side:f64= -1.0;while side<=1.0{
        solidBox(64.0+side*19.0,2.1,20.0,2.0,4.2,0.4);
        var i:i64=0;while i<8{
            let z=22.5+(i as f64)*5.0;let x=64.0+side*(12.67+noise(z,side)*1.6);
            material(0.17,0.31,0.118,0.081);solidBox(64.0+side*15.3,0.18,z,9.21,0.36,4.98);
            solid(x,4.0,z,0.68,8.0,0.68);
            material(0.64,0.431,0.214,0.36);
            box(64.0+side*10.47,0.16,z,0.32,0.32,4.98);
            box(64.0+side*7.64,0.012,z,0.12,0.024,4.97);
            bronze();tube(64.0+side*18.1,0.0,z,64.0+side*18.1,8.3,z,0.185,9);
            i+=1;
        }
        side+=2.0;
    }
    var i:i64=0;while i<25{
        let z=20.73+1.6*(i as f64);
        material(0.395,0.393,0.308,0.28);box(64.0,0.008,z,20.57,0.016,1.574);
        i+=1;
    }
    stencil("THE RED CANOPY",64.0,8.17,19.23,0.0,-1.0,0.086,2);
    stencil("SCALES UNITE",64.0,6.14,56.1,0.0,-1.0,0.187,2);
    stencil("BREAD AND SUNLIGHT",64.0,4.67,56.1,0.0,-1.0,0.112,0);
}
fn domeVertex(a:f64,p:f64,r:f64)->Joint{
    return joint(64.0+cos(a)*r*cos(p),5.2+r*sin(p),40.0+sin(a)*r*cos(p));
}
fn glassPoint(a:Joint){point(a.x,a.y,a.z,a.x,a.z,1.0);}
fn dome(ribs:bool){
    var i:i64=0;while i<48{
        let a=(i as f64)*0.130899694;let b=a+0.130899694;
        var j:i64=0;while j<12{
            let p=(j as f64)*0.130899694;let q=p+0.130899694;
            let u=domeVertex(a,p,21.5);let v=domeVertex(b,p,21.5);
            let w=domeVertex(a,q,21.5);let end=domeVertex(b,q,21.5);
            if !ribs && (u.z+v.z+w.z+end.z)*0.25>20.2 && !(u.z>59.9 && j==0 && absf(u.x-64.0)<5.9){
                surfaceMode= -3.2;material(0.59,0.85,0.76,0.024);
                glassPoint(u);glassPoint(v);glassPoint(w);glassPoint(v);glassPoint(w);glassPoint(end);
                surfaceMode=0.0;
            }
            material(0.203,0.345,0.247,0.42);
            if u.z>20.28 && ribs && i%2==0{tube(u.x,u.y,u.z,w.x,w.y,w.z,0.104,6);}
            if u.z>20.28 && v.z>20.28 && ribs && j%2==0{tube(u.x,u.y,u.z,v.x,v.y,v.z,0.077,6);}
            j+=1;
        }
        let u=domeVertex(a,0.0,21.5);let v=domeVertex(b,0.0,21.5);
        if !ribs && u.z>20.8 && v.z>20.8 && !(u.z>59.9 && absf(u.x-64.0)<5.9){
            material(0.152,0.319,0.218,0.34);tube(u.x,0.0,u.z,u.x,u.y,u.z,0.109,6);
            surfaceMode= -3.2;material(0.59,0.81,0.78,0.023);
            face(u.x,0.0,u.z,v.x-u.x,0.0,v.z-u.z,0.0,5.2,0.0,1.0);surfaceMode=0.0;
        }
        i+=1;
    }
}
// A bowed, tapered blade with paired coordinates along the central vein.
fn bladePoint(x:f64,y:f64,z:f64,a:f64,len:f64,r:f64,arch:f64,f:f64,s:f64){
    let lateral=s*r*sin(3.14159265*f)*(1.26-0.44*f);
    let lift=arch*4.0*f*(1.0-f)-0.165*len*f*f-absf(lateral)*0.34;
    point(x+cos(a)*len*f-sin(a)*lateral,y+lift,z+sin(a)*len*f+cos(a)*lateral,s,f,1.0-0.22*absf(s));
}
fn blade(x:f64,y:f64,z:f64,a:f64,len:f64,r:f64,arch:f64,n:i64){
    var i:i64=0;while i<n{
        let u=(i as f64)/(n as f64);let v=((i+1) as f64)/(n as f64);
        var s:f64= -1.0;while s<=1.0{
            bladePoint(x,y,z,a,len,r,arch,u,s);bladePoint(x,y,z,a,len,r,arch,u,0.0);bladePoint(x,y,z,a,len,r,arch,v,s);
            bladePoint(x,y,z,a,len,r,arch,v,s);bladePoint(x,y,z,a,len,r,arch,u,0.0);bladePoint(x,y,z,a,len,r,arch,v,0.0);s+=2.0;
        }
        i+=1;
    }
}
fn palm(){
    bindRigid(0);material(0.441,0.301,0.166,-0.28);
    var i:i64=0;while i<16{
        let y=0.48*(i as f64);let r=0.38-y*0.022;
        revolve(0.0,y,0.0,r,r-0.043,0.48,10);i+=1;
    }
    surfaceMode=0.81;i=0;while i<15{
        let a=(i as f64)*2.399963;let len=3.65+1.57*noise(a,6.3);
        bindPair(0,1+i,1);material(0.17+noise(a,2.0)*0.134,0.57+0.19*sin(a),0.103,0.061);
        let arch=0.39+noise(a,0.65)*1.63;
        blade(0.0,7.52,0.0,a,len,0.31,arch,8);
        var k:i64=1;while k<8{
            let f=(k as f64)/8.0;let d=f*len;let y=7.52+arch*4.0*f*(1.0-f)-0.165*len*f*f;
            var s:f64= -1.0;while s<=1.0{
                blade(cos(a)*d,y,sin(a)*d,a+s*0.91,1.17-f*0.62,0.118,0.042,2);s+=2.0;
            }
            k+=1;
        }
        i+=1;
    }
    surfaceMode=0.0;bindRigid(0);
    i=0;while i<3{
        var k:i64=0;let phase=2.09*(i as f64);var p=joint(1.22*cos(phase),8.35,1.22*sin(phase));
        while k<12{
            let f=(k as f64)*0.47;let q=joint(1.28*cos(phase+f*0.35),7.88-f,1.38*sin(phase+f*0.35));
            material(0.107,0.314,0.081,0.145);tube(p.x,p.y,p.z,q.x,q.y,q.z,0.037,5);p=q;k+=1;
        }
        i+=1;
    }
}
fn orchids(){
    bindPair(0,1,1);surfaceMode=0.81;
    var k:i64=0;while k<11{
        let a=(k as f64)*2.399963;material(0.122,0.57+0.12*sin(a),0.16,0.096);
        blade(0.0,0.32,0.0,a,1.82,0.31,0.48+0.32*cos(a),6);k+=1;
    }
    surfaceMode=0.0;bindRigid(0);tube(0.0,0.0,0.0,0.13,1.68,0.05,0.034,6);
    k=0;while k<3{
        var j:i64=0;let x=0.13+0.32*sin((k as f64)*2.1);let y=1.68-0.17*(k as f64);
        tube(0.13,1.68,0.05,x,y,0.05,0.025,5);
        while j<6{
            material(1.27,0.21+0.38*noise(x,y),0.62+0.28*sin(y*3.0),0.13);
            let a=1.04719755*(j as f64)+x;blade(x,y,0.05,a,0.44,0.18,0.15,4);j+=1;
        }
        material(1.57,0.82,0.048,0.11);oval(x,y+0.064,0.05,0.115,0.094,0.105,0.0,0.13,7);k+=1;
    }
}
fn bakeGarden(){
    modelOn=false;beginRest(4);palm();endRest(4);beginRest(5);orchids();endRest(5);
    beginRest(7);rainTree();endRest(7);
    bakeMarchers();
    bakePerformers();
}
fn gardenWorld(t:f64){
    if !skinReady || eyeX<33.0 || eyeZ<9.0 || (eyeZ>60.0 && ((visibleRooms(10)&16)==0 || cos(yaw)>0.42)){return;}
    var s:f64= -1.0;while s<=1.0{
        var i:i64=0;while i<8{
            let z=22.5+5.0*(i as f64);let x=64.0+s*(12.67+noise(z,s)*1.6);
            let a=z*0.79+s*1.38;
            worldRoot(x,0.36,z,cos(a),sin(a));
            poseJoint(0,0,joint(0.0,0.0,0.0),joint(0.0,0.0,0.0),0.077*sin(a),0.0,0.128*cos(a),1.0,0.76+0.84*noise(z,s));
            var k:i64=0;while k<15{
                let u=(k as f64)*0.49+a;
                bendJoint(k+1,0,joint(0.0,7.52,0.0),0.069*sin(t*1.78+u),0.042*cos(t+u),0.095*sin(t*1.17+u));k+=1;
            }
            queueSkin(4,16,0.0);
            worldRoot(64.0+s*(10.88+noise(a,z)),0.36,z+0.29,cos(a),sin(a));
            bendJoint(1,0,joint(0.0,0.32,0.0),0.13*cos(t*1.71+z),0.0,0.11*sin(t*2.39+a));queueSkin(5,2,0.0);i+=1;
        }
        s+=2.0;
    }
    grove(t);procession(t);
}
// Branch and blade meshes share the same hierarchical palette as limbs.
fn rainTree(){
    bindRigid(0);material(0.35,0.22,0.104,-0.28);
    revolve(0.0,0.0,0.0,0.79,0.342,4.52,16);
    var i:i64=0;while i<8{
        let a=(i as f64)*2.399963;let c=cos(a);let s=sin(a);
        bindRigid(0);material(0.29,0.21,0.119,-0.28);
        tube(0.42*c,1.42,0.42*s,1.83*c,0.06,1.83*s,0.216,7);
        let y=4.23+0.47*(i as f64);
        bindRigid(i+1);tube(0.0,3.8,0.0,2.52*c,y+0.64,2.52*s,0.168,7);
        var j:i64=0;while j<4{
            let u=a+0.62*sin((j as f64)*1.83);
            let d=2.86+noise(u,y)*2.49;let x=d*cos(u);let z=d*sin(u);let v=y+1.23+1.26*noise(y,u);
            material(0.358,0.247,0.13,-0.28);
            tube(2.52*c,y+0.64,2.52*s,x,v,z,0.082,6);
            var k:i64=0;surfaceMode=0.81;while k<9{
                let b=(k as f64)*2.39996+u;let f=noise(b,x);
                material(0.18+f*0.22,0.426+f*0.39,0.072+f*0.098,0.072);
                blade(x,v,z,b,1.27+f*1.34,0.372+f*0.33,0.18+0.62*noise(z,b),3);k+=1;
            }
            surfaceMode=0.0;j+=1;
        }
        i+=1;
    }
}
fn grove(t:f64){
    var s:f64= -1.0;while s<=1.0{
        var i:i64=0;while i<5{
            let z=25.3+(i as f64)*7.28;let a=z*0.31+s*2.35;
            worldRoot(64.0+s*(13.67+1.33*sin(a)),0.34,z,cos(a),sin(a));
            var k:i64=0;while k<8{
                let b=a+(k as f64)*0.84;
                bendJoint(k+1,0,joint(0.0,3.8,0.0),0.038*sin(t*1.25+b),0.032*cos(t*0.91+b),0.029*sin(t*1.86-b));k+=1;
            }
            queueSkin(7,9,0.0);i+=1;
        }
        i=0;while i<9{
            let z=23.54+4.14*(i as f64);let a=1.6*s+z*0.48;
            worldRoot(64.0+s*(10.44+0.68*sin(a)),0.23,z,cos(a),sin(a));
            poseJoint(0,0,joint(0.0,0.0,0.0),joint(0.0,0.0,0.0),0.0,0.0,0.0,1.18,1.2+0.58*noise(z,s));
            bendJoint(1,0,joint(0.0,0.32,0.0),0.16*cos(t*1.7+a),0.0,0.089*sin(t*2.42+a));queueSkin(5,2,0.0);i+=1;
        }
        s+=2.0;
    }
}
