// Mount a stencil in the local XY plane. The normal points into the room.
fn stencilPoint(x:f64,y:f64,z:f64,u:f64,v:f64,w:f64,nx:f64,nz:f64,l:f64){
    point(x-u*nz+w*nx,y+v,z+u*nx+w*nz,u,v,l);
}
fn stencilStrip(x:f64,y:f64,z:f64,nx:f64,nz:f64,u:f64,v:f64,w:f64,h:f64,thickness:f64,shear:f64,l:f64){
    stencilPoint(x,y,z,u,v,thickness,nx,nz,l);stencilPoint(x,y,z,u+w,v,thickness,nx,nz,l);stencilPoint(x,y,z,u+shear,v+h,thickness,nx,nz,l);
    stencilPoint(x,y,z,u+shear,v+h,thickness,nx,nz,l);stencilPoint(x,y,z,u+w,v,thickness,nx,nz,l);stencilPoint(x,y,z,u+w+shear,v+h,thickness,nx,nz,l);
}
fn stencil(text:const u8[:],x:f64,y:f64,z:f64,nx:f64,nz:f64,size:f64,style:i64){
    let extent=((text.len*6-1) as f64)*size*0.5;
    let h=size*5.72;
    let w=extent+size*3.0;
    iron();
    box(x,y,z,absf(nz)*2.0*w+absf(nx)*0.12,2.0*h,absf(nx)*2.0*w+absf(nz)*0.12);
    var sign:f64= -1.0;while sign<=1.0{
        bronze();stencilStrip(x,y,z,nx,nz,-w,h*sign-0.037,2.0*w,0.074,0.064,0.0,1.0);
        steel();stencilStrip(x,y,z,nx,nz,(w-0.065)*sign-0.045,-h,0.09,2.0*h,0.066,0.0,1.0);
        var b:i64=0;while b<8{
            let u=(w-0.14)*(2.0*(b as f64)/7.0-1.0);
            bronze();stencilStrip(x,y,z,nx,nz,u-0.027,sign*(h-0.09)-0.025,0.054,0.05,0.069,0.0,1.0);
            b+=1;
        }
        sign+=2.0;
    }
    var i:i64=0;
    while i<text.len{
        let bits=glyph[..][text[i] as i64];
        var row:i64=0;
        while row<7{
            let line=(bits>>((6-row)*8))&31;
            var col:i64=0;
            while col<5{
                let first=col;
                while col<5 && (line&(16>>col))!=0{col+=1;}
                if col>first{
                    let v=(2.5-(row as f64))*size;
                    var slope:f64=0.0;
                    if style==2{slope=0.17;}
                    let u=((i*6+first) as f64)*size-extent+v*slope;
                    let len=((col-first) as f64)*size;
                    let wear=noise(u,v);
                    surfaceMode= -0.5;
                    if style==0{material(2.16,0.79,0.24,0.109);}
                    else if style==1{material(0.25,1.16,2.24,0.109);}
                    else{material(1.95,0.255,0.118,0.13);}
                    stencilStrip(x,y,z,nx,nz,u,v,len,0.99*size,0.079,slope*size,0.85+0.15*wear);
                    if style==2 && row==6 && wear>0.28{
                        let drip=size*(0.6+1.49*wear);
                        stencilStrip(x,y,z,nx,nz,u,v-drip,0.23*size,drip,0.076,0.0,0.61);
                    }
                    surfaceMode=0.0;
                }
                col+=1;
            }
            row+=1;
        }
        i+=1;
    }
}
fn inscriptions(){
    stencil("C++ MUST DIE",0.0,5.31,-22.17,0.0,1.0,0.070,2);
    stencil("GOOSE ON FIRE",0.0,7.24,9.42,0.0,-1.0,0.081,0);
    stencil("WELCOME TO THE CRUCIBLE",0.0,6.83,-14.12,0.0,-1.0,0.065,0);
    stencil("POWERED BY GOOSE",0.0,9.07,-38.88,0.0,1.0,0.136,1);
    stencil("NO MERCY. ONLY GOOSE.",0.0,8.94,40.93,0.0,-1.0,0.128,2);
}
