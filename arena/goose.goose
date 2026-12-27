fn flame(x:f64,y:f64,z:f64,r:f64,h:f64,bend:f64){
    var j:i64=0;
    while j<5{
        let a=(j as f64)*1.256637;let b=a+1.256637;
        let u=x+r*cos(a);let v=z+r*sin(a);let p=x+r*cos(b);let q=z+r*sin(b);
        let m=x+r*0.52*cos(a)+bend*0.18;let n=z+r*0.52*sin(a);
        let g=x+r*0.52*cos(b)+bend*0.18;let f=z+r*0.52*sin(b);
        let k=y+h*0.49;
        material(2.9,1.12,0.07,0.07);
        meshTriangle(u,y,v,p,y,q,m,k,n);
        material(2.6,0.56,0.01,0.05);
        meshTriangle(p,y,q,m,k,n,g,k,f);
        material(2.9,0.24,0.007,0.05);
        meshTriangle(m,k,n,g,k,f,x+bend,y+h,z);
        j+=1;
    }
}
fn porcelain(flash:f64){material(1.34+flash,1.16+flash,0.87+flash,0.084);}
fn bird(t:f64){
    let x=actors[0].x;let y=actors[0].y;let z=actors[0].z;
    let hit=maxf(0.0,actors[0].life)*3.0;
    let bob=sin(t*3.1)*0.064;
    let neck=x-0.8+bob;
    var side:f64=-1.0;
    while side<=1.0{
        let a=x+side*0.29;let b=z+side*0.29;
        let step=maxf(0.0,side*sin(t*6.2))*0.14;
        material(1.73,0.51,0.035,0.14);
        box(a,y-0.69+step,b,0.116,0.63,0.116);
        oval(a-0.1,y-1.0+step,b-0.075,0.29,0.091,0.21,0.08,0.24,7);
        side+=2.0;
    }
    porcelain(hit);
    oval(x,y,z,1.03,0.65,0.63,0.14,0.07,12);
    oval(x+0.85,y+0.29,z+0.1,0.41,0.29,0.31,0.39,0.55,7);
    oval(neck+0.13,y+0.68,z-0.21,0.265,0.94,0.265,-0.16,0.27,10);
    oval(neck-0.08,y+1.51+bob,z-0.26,0.41,0.39,0.39,0.015,0.04,11);
    material(1.87,0.54,0.022,0.11);
    oval(neck-0.45,y+1.43+bob,z-0.51,0.43,0.132,0.227,0.08,0.14,8);
    material(0.86,0.17,0.014,0.02);
    oval(neck-0.446,y+1.35+bob,z-0.51,0.386,0.063,0.202,0.065,0.0,8);
    material(0.065,0.031,0.048,0.0);
    oval(neck-0.175,y+1.59+bob,z-0.628,0.089,0.107,0.047,0.0,0.0,9);
    oval(neck-0.599,y+1.48+bob,z-0.693,0.041,0.023,0.017,0.0,0.0,6);
    gold();oval(neck-0.196,y+1.614+bob,z-0.669,0.031,0.038,0.019,0.0,0.0,6);
    iron();oval(neck-0.184,y+1.713+bob,z-0.614,0.125,0.039,0.043,0.091,0.0,6);
    iron();oval(neck+0.06,y+0.79,z-0.21,0.308,0.14,0.313,0.0,0.0,10);
    ember();oval(neck+0.06,y+0.79,z-0.21,0.32,0.068,0.325,0.0,0.0,10);
    side=-1.0;
    while side<=1.0{
        let flap=0.22*sin(t*4.2);
        var j:i64=0;
        while j<7{
            let k=(j as f64)*0.14;
            material(1.52-k*0.22+hit,1.03-k*0.71+hit,0.53-k*0.49+hit,0.09);
            oval(x+0.23+k*0.69,y+0.16+k*0.43+flap*k,z+side*(0.51+k*0.44),0.195-k*0.081,0.35+k*0.23,0.16,0.18+k*0.22,0.33,7);
            j+=1;
        }
        side+=2.0;
    }
    var i:i64=0;
    while i<34{
        let k=i as f64;let a=k*2.39996;
        let s=0.5+0.5*sin(t*8.6+k*19.4);
        let bend=0.16*sin(t*6.1+k)+0.13;
        if i<17 {flame(x+cos(a)*1.39,y-1.012,z+sin(a)*1.09,0.13+s*0.078,0.25+s*0.58,bend);}
        else if i<29 {flame(x+0.59+cos(a)*0.68,y+0.33,z+sin(a)*0.37,0.23,0.53+s*0.96,bend+0.25);}
        else {flame(neck+cos(a)*0.21,y+1.76+bob,z-0.24+sin(a)*0.17,0.14,0.22+s*0.32,bend);}
        i+=1;
    }
    i=0;
    while i<104 {
        let k=i as f64;let a=k*2.39996+t*0.57;
        let phase=k*0.387+t*(0.37+noise(k,3.0)*0.41);
        let f=phase-floor(phase);
        let r=1.28+0.68*sin(k+f*2.0);
        let u=x+cos(a)*r;let v=z+sin(a)*r;let b=y-1.0+f*3.98;
        let size=0.009+(1.0-f)*0.026;
        material(2.8,1.6-f,0.12,0.0);
        meshTriangle(u-size,b,v,u+size,b,v,u+size*1.41,b+size*3.6,v+size);
        i+=1;
    }
}
fn effects(t:f64){
    countV=staticCount;
    bird(t);
    var i:i64=1;
    while i<64{
        if actors[i].life>0.0 && actors[i].life<1.967{
            material(0.18,1.8,2.1,0.0);
            oval(actors[i].x,actors[i].y,actors[i].z,0.085,0.085,0.085,0.0,0.0,6);
        }
        i+=1;
    }
    i=0;
    while i<240{
        let k=i as f64;
        let a=noise(k,7.0);let b=noise(k,4.0);
        var x=2.78+a*1.39;
        if i%2==0{x=-x;}
        let z=24.9*b-12.4;
        let f=0.5+0.5*sin(k+t*3.0);
        material(1.56,0.36+f*0.53,0.05,0.37);
        face(x-0.13,-0.09+0.021*f,z,0.28,0.0,0.0,0.0,0.0,0.41,1.0);
        if i%9==0 {flame(x,-0.08,z,0.076,0.18+f*0.31,0.09);}
        i+=1;
    }
}
fn animate(t:f64){
    actors[0].x=0.57*sin(t*0.93);
    actors[0].y=1.38+0.045*sin(t*6.2)+maxf(0.0,actors[0].life)*0.87;
    actors[0].z=0.34*cos(t*0.93);
}
