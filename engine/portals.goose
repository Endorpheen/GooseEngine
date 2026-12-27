var portalStyle:i64= -1;
// Portals own an orthonormal horizontal frame. Local X runs along the
// opening, local Z is its normal. Each leaf supplies one pose to drawing,
// body collision and segment queries.
struct Portal {
    x:f64,y:f64,z:f64,c:f64,s:f64,half:f64,h:f64,
    mass:f64,latch:f64,travel:f64,velocity:f64,hold:f64,sign:f64,style:i64,opening:bool
}
struct Leaf {
    x:f64,y:f64,z:f64,c:f64,s:f64,half:f64,h:f64,thickness:f64
}
var doors:Portal[40];var leaves:Leaf[80];var doorCount:i64=0;
var doorSounds:bool=true;var portalCPU:bool=false;
fn leafAt(g:Portal,sign:f64)->Leaf{
    let f=g.travel;
    var angle:f64=0.0;var bottom=g.y;var h=g.h;
    var span=g.half;var center=sign*g.half*0.5;var depth:f64=0.0;
    if g.style<2{
        var arc=1.562;if g.style==1{arc=1.636;}
        angle= -sign*g.sign*arc*f;
        center=sign*g.half*(1.0-0.5*cos(angle));
        depth= -sign*g.half*0.5*sin(angle);
    }else if g.style==2{
        bottom+=g.h*1.012*f;
    }else if g.style==3{
        let travel=clamp((f-0.098)/0.902,0.0,1.0);
        center+=sign*g.half*1.018*travel;
        depth=g.sign*0.208*minf(1.0,f*10.0);
    }else if g.style==4{
        span*=1.0-0.929*f;center=sign*(g.half-span*0.5);
        depth=g.sign*0.31*sin(f*3.141592654);
    }else{
        span*=1.0-0.958*f;center=sign*(g.half-span*0.5);
        h*=1.0-0.91*f;bottom+=0.5*(g.h-h);
        angle=sign*6.283185307*f;
    }
    return Leaf{x:g.x+center*g.c-depth*g.s,y:bottom,z:g.z+center*g.s+depth*g.c,
        c:g.c*cos(angle)-g.s*sin(angle),s:g.s*cos(angle)+g.c*sin(angle),half:span*0.5,h:h,thickness:0.156};
}
fn refreshLeaves(id:i64){
    let g=doors[..][id];leaves[id*2]=leafAt(g,-1.0);leaves[id*2+1]=leafAt(g,1.0);
}
fn addDoor(x:f64,y:f64,z:f64,angle:f64,width:f64,height:f64,style:i64,kg:f64){
    if doorCount>=40 || style<0 || style>=6 || width<=0.0 || height<=0.0 || kg<=0.0{finish(210);}
    doors[doorCount]=Portal{x:x,y:y,z:z,c:cos(angle),s:sin(angle),half:width*0.5,h:height,mass:kg,latch:0.0,
        travel:0.0,velocity:0.0,hold:0.0,sign:1.0,style:style,opening:false};
    refreshLeaves(doorCount);doorCount+=1;
}
fn leafTouches(p:Leaf,x:f64,y:f64,z:f64,r:f64,h:f64)->bool{
    if y>=p.y+p.h || y+h<=p.y{return false;}
    let dx=x-p.x;let dz=z-p.z;
    let u=maxf(0.0,absf(dx*p.c+dz*p.s)-p.half);
    let v=maxf(0.0,absf(dz*p.c-dx*p.s)-p.thickness);
    return u*u+v*v<=r*r;
}
fn portalWallHit(x:f64,y:f64,z:f64,r:f64,h:f64)->bool{
    var i:i64=0;while i<doorCount{
        let k=i;i+=1;
        if absf(doors[..][k].x-x)>5.2+r || absf(doors[..][k].z-z)>5.2+r{continue;}
        if leafTouches(leaves[..][k*2],x,y,z,r,h) || leafTouches(leaves[..][k*2+1],x,y,z,r,h){return true;}
    }
    return false;
}
fn leafRay(p:Leaf,x:f64,y:f64,z:f64,dx:f64,dy:f64,dz:f64,r:f64,limit:f64)->f64{
    let u=x-p.x;let v=z-p.z;
    var enter:f64=0.0;var leave=limit;var i:i64=0;
    while i<3{
        var q=u*p.c+v*p.s;var d=dx*p.c+dz*p.s;var size=p.half+r;
        if i==1{q=v*p.c-u*p.s;d=dz*p.c-dx*p.s;size=p.thickness+r;}
        if i==2{q=y-p.y-p.h*0.5;d=dy;size=p.h*0.5+r;}
        if absf(d)<0.0000001{if absf(q)>size{return limit;}}
        else{
            let a=(-size-q)/d;let b=(size-q)/d;
            enter=maxf(enter,minf(a,b));leave=minf(leave,maxf(a,b));
            if enter>leave{return limit;}
        }
        i+=1;
    }
    return enter;
}
fn castDoors(x:f64,y:f64,z:f64,dx:f64,dy:f64,dz:f64,r:f64,limit:f64)->f64{
    var t=limit;var i:i64=0;while i<doorCount{
        let k=i;i+=1;
        if absf(x-doors[..][k].x)>5.2+absf(dx)*t+r || absf(z-doors[..][k].z)>5.2+absf(dz)*t+r{continue;}
        t=leafRay(leaves[..][k*2],x,y,z,dx,dy,dz,r,t);t=leafRay(leaves[..][k*2+1],x,y,z,dx,dy,dz,r,t);
    }
    return t;
}
fn portalSensor(g:Portal,x:f64,y:f64,z:f64)->bool{
    let u=x-g.x;let v=z-g.z;
    return y>=g.y-0.23 && y<g.y+g.h && absf(u*g.c+v*g.s)<g.half+0.38 && absf(v*g.c-u*g.s)<8.16;
}
fn driveDoors(dt:f64){
    var i:i64=0;while i<doorCount{
        let k=i;i+=1;
        let nearby=absf(doors[..][k].x-eyeX)<8.35 && absf(doors[..][k].z-eyeZ)<8.35;
        var g=doors[..][k];
        var request=nearby && portalSensor(g,eyeX,feet+0.85,eyeZ);
        if active && waveNo>0{
            if bossLive{request=request || portalSensor(g,actors[0].x,actors[0].y,actors[0].z);}
            else{var j:i64=0;while j<spawned{
                let a=flock[..][j];if a.hp>0 && portalSensor(g,a.x,a.y,a.z){request=true;}j+=1;
            }}
        }
        if !request && g.hold<=0.0 && g.travel==0.0 && g.velocity==0.0 && g.latch==0.0{continue;}
        if request{
            if g.travel<0.001 && !g.opening{
                g.sign=1.0;if (eyeZ-g.z)*g.c-(eyeX-g.x)*g.s>0.0{g.sign= -1.0;}
            }
            g.hold=1.64;
        }else{g.hold=maxf(0.0,g.hold-dt);}
        let opening=g.hold>0.0;
        if opening!=g.opening && doorSounds && nearby{
            soundAt(25+g.style,g.x,g.y+1.47,g.z,1.13+g.mass*0.00017);
        }
        g.opening=opening;
        let release=0.074+0.000072*g.mass;
        if opening{g.latch=minf(1.0,g.latch+dt/release);}
        else if g.travel==0.0{g.latch=maxf(0.0,g.latch-dt/release);}
        var target:f64=0.0;if opening && g.latch>=1.0{target=1.0;}
        let old=g.travel;var inertia=g.mass;var drive:f64=76000.0;
        if g.style<2{inertia=g.mass*g.half*g.half/3.0;drive=152000.0;}
        let damping=1.83*sqrt(inertia*drive);
        let force=drive*(target-g.travel)-damping*g.velocity;
        let acceleration=clamp(force/inertia,-8.25,8.25);
        let cruise=1.17+0.23*sqrt(520.0/g.mass);
        let brake=sqrt(2.0*6.11*absf(target-g.travel));
        let limit=minf(cruise,brake);
        g.velocity=clamp(g.velocity+dt*acceleration,-limit,limit);
        g.travel=clamp(g.travel+dt*g.velocity,0.0,1.0);
        if absf(target-g.travel)<0.001 && absf(g.velocity)<0.028{g.travel=target;g.velocity=0.0;}
        if nearby && (leafTouches(leafAt(g,-1.0),eyeX,feet,eyeZ,0.316,1.84) || leafTouches(leafAt(g,1.0),eyeX,feet,eyeZ,0.316,1.84)){
            if g.travel<old{g.travel=old;g.velocity=0.0;g.hold=1.45;}
        }
        if doorSounds && nearby && old!=g.travel && (g.travel==0.0 || g.travel==1.0){
            soundAt(6,g.x,g.y+0.36,g.z,0.66+0.00049*g.mass);
        }
        doors[k]=g;if old!=g.travel{refreshLeaves(k);}
    }
}
fn doorFrame(g:Portal)->Transform{
    return Transform{u:joint(g.c*g.half/3.0,0.0,g.s*g.half/3.0),v:joint(0.0,g.h/6.0,0.0),w:joint(-g.s,0.0,g.c),p:joint(g.x,g.y,g.z)};
}
fn leafPose(p:Leaf,sign:f64)->Transform{
    return Transform{u:joint(p.c*p.half/1.5,0.0,p.s*p.half/1.5),v:joint(0.0,p.h/6.0,0.0),w:joint(-p.s,0.0,p.c),p:joint(p.x-sign*p.c*p.half,p.y,p.z-sign*p.s*p.half)};
}
fn gateEmitter()->bool{
    var distance:f64=89.0;var id:i64= -1;var i:i64=0;
    while i<doorCount{
        let g=doors[..][i];let dx=g.x-eyeX;let dz=g.z-eyeZ;
        let d=dx*dx+dz*dz;
        if d<distance && eyeY>=g.y && eyeY<=g.y+g.h{distance=d;id=i;}i+=1;
    }
    if id<0{return false;}
    let g=doors[..][id];var side:f64=1.0;if (eyeZ-g.z)*g.c-(eyeX-g.x)*g.s<0.0{side= -1.0;}
    setEmitter(g.x-g.s*side*1.93,g.y+g.h*0.81,g.z+g.c*side*1.93,2.1+g.travel*1.67);return true;
}
// Flood through open apertures, treating refractive surfaces as connected.
// Each bit identifies a room. Boundary doors remain visible from either side.
var chamberLinks:i64[40];
fn visibleRooms(cameraRoom:i64)->i64{
    var mask=1<<cameraRoom;var old:i64=0;
    while old!=mask{
        old=mask;var i:i64=0;while i<doorCount{
            let link=chamberLinks[..][i];
            if (mask&link)!=0 && (doors[..][i].travel>0.0 || doors[..][i].style==5){mask=mask|link;}
            i+=1;
        }
    }
    return mask;
}
