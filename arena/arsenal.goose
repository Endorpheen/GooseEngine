// Slot zero is the legacy plasma caster. A projectile keeps its launch type
// even if the player changes weapons before it lands.
var equipped:i64=0;
var unlocked:bool[5];
var magazines:i64[5];
var stocks:i64[5];
var shotType:i64[64];
var switchTime:f64=0.0;
var lastWeapon:i64=0;
var racks:f64[8];
var projectilesFired:i64=0;
var attackDamage:i64=1;
fn weaponName(id:i64)->const u8[:]{
    if id==1{return "ARC SHOTGUN";}if id==2{return "RIPPER";}
    if id==3{return "HELL ROCKET";}if id==4{return "SINGULARITY";}return "PLASMA";
}
fn ammoName(id:i64)->const u8[:]{
    if id==1{return "SHELLS";}if id==2{return "BOLTS";}if id==3{return "ROCKETS";}if id==4{return "CORES";}return "CELLS";
}
fn capacity(id:i64)->i64{
    if id==1{return 8;}if id==2{return 72;}if id==3{return 4;}if id==4{return 2;}return 36;
}
fn refillCount(id:i64)->i64{
    if id==1{return 6;}if id==2{return 48;}if id==3{return 3;}if id==4{return 1;}return 36;
}
fn maxStock(id:i64)->i64{
    if id==4{return 3;}return capacity(id)*3;
}
fn intervalFor(id:i64)->f64{
    if id==1{return 0.79;}if id==2{return 0.074;}if id==3{return 0.93;}if id==4{return 1.53;}return 0.18;
}
fn powerOf(id:i64)->i64{
    if id==3{return 7;}if id==4{return 16;}return 1;
}
fn hueOf(id:i64)->i64{
    if id==1{return 0xffc25e;}if id==2{return 0xa2ff68;}if id==3{return 0xff5523;}if id==4{return 0xe6a8ff;}return 0x67e6ec;
}
fn weaponLight(id:i64){
    if id==1{material(2.72,1.28,0.12,0.0);}
    else if id==2{material(0.47,1.74,1.47,0.0);}
    else if id==3{material(2.72,0.32,0.022,0.0);}
    else if id==4{material(1.71,0.42,3.54,0.0);}
    else{material(0.18,1.8,2.1,0.0);}
}
fn resetArsenal(){
    equipped=0;lastWeapon=0;switchTime=0.0;projectilesFired=0;attackDamage=1;nextActor=1;
    var i:i64=0;while i<5{unlocked[i]=i==0;magazines[i]=0;stocks[i]=0;i+=1;}
    i=0;while i<8{racks[i]=0.0;i+=1;}
}
fn selectWeapon(id:i64){
    if id<0 || id>=5 || !unlocked[..][id] || id==equipped{return;}
    magazines[equipped]=ammo;stocks[equipped]=reserve;
    equipped=id;ammo=magazines[..][id];reserve=stocks[..][id];
    reloadTime=0.0;switchTime=0.22;soundAt(9,eyeX,eyeY,eyeZ,0.79);
}
fn wheel(dir:i64){
    var i:i64=1;
    while i<5{
        let id=(equipped+dir*i+5)%5;
        if unlocked[..][id]{selectWeapon(id);return;}i+=1;
    }
}
fn addAmmo(id:i64,rounds:i64){
    if id==equipped{reserve+=rounds;if reserve>maxStock(id){reserve=maxStock(id);}}
    else{stocks[id]+=rounds;if stocks[..][id]>maxStock(id){stocks[id]=maxStock(id);}}
}
fn rackX(i:i64)->f64{
    if i==0{return -2.07;}
    if i==1{return 5.29;}if i==4{return -14.55;}if i==5{return 14.41;}
    if i==6{return 21.3;}if i==7{return -8.0;}return 0.0;
}
fn rackY(i:i64)->f64{
    if i==2 || i==6{return 3.6;}if i==3 || i==7{return 6.0;}return 0.0;
}
fn rackZ(i:i64)->f64{
    if i==0{return -8.12;}if i==1{return -8.84;}if i==2{return -20.21;}
    if i==3{return 34.18;}if i==4{return 7.72;}if i==5{return -7.89;}
    if i==6{return 28.7;}return -34.04;
}
fn rackTick(dt:f64){
    var i:i64=0;
    while i<8{
        racks[i]-=dt;
        if racks[..][i]<=0.0 && absf(eyeX-rackX(i))<0.92 && absf(eyeZ-rackZ(i))<0.92 && absf(feet-rackY(i))<1.38{
            let id=1+i%4;
            if !unlocked[..][id]{
                unlocked[id]=true;magazines[id]=capacity(id);stocks[id]=refillCount(id);
                selectWeapon(id);pickedKind=4;
            }else{
                addAmmo(id,refillCount(id));pickedKind=5;
            }
            lastWeapon=id;racks[i]=22.0;picked=1.65;soundAt(14,eyeX,eyeY,eyeZ,0.82);
        }
        i+=1;
    }
}
fn shoot(){
    ammo-=1;var kind:i64=1;if equipped!=0{kind=17+equipped;}
    soundAt(kind,eyeX,eyeY,eyeZ,1.1);projectilesFired+=1;
    var shots:i64=1;var speed:f64=23.0;
    if equipped==1{shots=7;speed=32.0;}
    if equipped==2{speed=45.0;}if equipped==3{speed=17.5;}if equipped==4{speed=40.0;}
    if owns(4){speed*=1.3;}
    var j:i64=0;
    while j<shots{
        let i=nextActor;nextActor=1+nextActor%63;
        var a=yaw;var b=pitch;
        if j>0{let f=((j-1) as f64)*1.04719755;a+=0.091*cos(f);b+=0.078*sin(f);}
        if equipped==2{a+=0.012*sin(matchTime*43.0);b+=0.009*cos(matchTime*63.0);}
        actors[i]=Actor{x:eyeX,y:eyeY,z:eyeZ,vx:sin(a)*cos(b)*speed,vy:sin(b)*speed,vz:cos(a)*cos(b)*speed,life:2.0};
        shotType[i]=equipped;j+=1;
    }
    cooldown=intervalFor(equipped);if owns(3){cooldown*=0.8;}
}
fn splash(x:f64,y:f64,z:f64,skip:i64,id:i64){
    if id<3{return;}
    var radius:f64=3.45;if id==4{radius=5.22;}
    var i:i64=0;
    while i<5{
        let h=flock[..][i];
        if i!=skip && h.hp>0{
            let dx=h.x-x;let dy=h.y-y;let dz=h.z-z;
            if dx*dx+dy*dy+dz*dz<radius*radius && cast(x,y,z,dx,dy,dz,0.001)>=1.0{strikeHunter(i,4);}
        }
        i+=1;
    }
    if bossLive && skip!= -2{
        let dx=actors[0].x-x;let dy=actors[0].y-y;let dz=actors[0].z-z;
        if dx*dx+dy*dy+dz*dz<radius*radius && cast(x,y,z,dx,dy,dz,0.001)>=1.0{
            let dist=sqrt(dx*dx+dy*dy+dz*dz);
            attackDamage=1+((powerOf(id) as f64)*(1.0-dist/radius)) as i64;
            hits+=1;actors[0].life=0.32;explodeAt(x,y,z,true);
        }
    }
}
fn storeArsenal(){
    checkpoint[90]=equipped as f64;magazines[equipped]=ammo;stocks[equipped]=reserve;
    var i:i64=0;while i<5{
        checkpoint[91+i]=0.0;if unlocked[..][i]{checkpoint[91+i]=1.0;}
        checkpoint[96+i]=magazines[..][i] as f64;checkpoint[101+i]=stocks[..][i] as f64;i+=1;
    }
    i=0;while i<8{checkpoint[106+i]=racks[..][i];i+=1;}
}
fn restoreArsenal(){
    var i:i64=0;while i<5{
        unlocked[i]=checkpoint[91+i]==1.0;magazines[i]=checkpoint[96+i] as i64;stocks[i]=checkpoint[101+i] as i64;i+=1;
    }
    equipped=checkpoint[90] as i64;if equipped<0 || equipped>4{equipped=0;}
    i=0;while i<8{racks[i]=checkpoint[106+i];i+=1;}
}
