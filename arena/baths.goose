// Two low passages beneath the east catwalk. The upper gallery stays continuous.
fn bathEntrance(){
    solidBox(30.0,6.9,0.0,0.62,7.4,46.0);
    solidBox(30.0,1.6,0.0,0.62,3.2,16.0);
    var s:f64= -1.0;while s<=1.0{
        steel();solidBox(30.0,1.6,s*17.5,0.62,3.2,11.0);
        material(0.25,1.64,1.98,0.06);box(29.59,2.95,s*10.0,0.16,0.11,4.0);
        s+=2.0;
    }
}
fn porcelain(){surfaceMode=0.46;material(0.78,0.875,0.86,0.28);}
fn portalWall(x:f64,h:f64){
    solidBox(x,h*0.5,0.0,0.44,h,14.0);
    var s:f64= -1.0;while s<=1.0{
        solidBox(x,h*0.5,s*16.5,0.44,h,7.0);
        solidBox(x,h*0.5+2.5,s*10.0,0.44,h-5.0,6.0);
        s+=2.0;
    }
}
fn bathDistrict(){
    reservoir=Reservoir{x:64.0,z:0.0,w:10.0,d:12.0,level: -0.15,bed: -3.6};
    material(0.61,0.21,0.294,0.19);
    solidBox(38.0,-0.36,0.0,16.0,0.72,40.0);
    solidBox(38.0,8.15,0.0,16.0,0.3,40.0);portalWall(46.0,9.0);
    var s:f64= -1.0;while s<=1.0{
        material(0.67,0.28,0.29,0.19);solidBox(38.0,4.0,20.0*s,16.0,8.0,0.47);
        var i:i64=0;while i<7{
            if i==3{i+=1;continue;}
            let z=s*(1.8+2.76*(i as f64));
            material(0.83,0.5,0.41,0.21);revolve(38.0,0.0,z,0.59,0.42,6.96,24);
            solid(38.0,3.5,z,1.0,7.0,1.0);
            revolve(38.0,6.96,z,0.42,1.47,1.04,24);
            material(2.42,0.221,0.54,0.0);revolve(38.0,0.08,z,0.66,0.66,0.067,24);
            box(40.0,7.87,z,11.3,0.073,0.105);
            i+=1;
        }
        stencil("NO LIFEGUARD",45.23,7.019,10.0*s,-1.0,0.0,0.084,1);
        s+=2.0;
    }
    porcelain();
    solidBox(50.0,-1.97,0.0,8.0,3.94,40.0);solidBox(78.0,-1.97,0.0,8.0,3.94,40.0);
    solidBox(64.0,-3.8,0.0,20.0,0.4,24.0);
    solidBox(64.0,12.12,0.0,36.0,0.24,40.0);
    portalWall(82.0,12.0);
    s= -1.0;while s<=1.0{
        porcelain();solidBox(64.0,-1.97,16.0*s,20.0,3.94,8.0);
        if s<0.0{solidBox(53.5,6.0,-20.0,15.0,12.0,0.48);solidBox(74.5,6.0,-20.0,15.0,12.0,0.48);solidBox(64.0,9.0,-20.0,6.0,6.0,0.48);}
        else{solidBox(53.5,6.0,20.0,15.0,12.0,0.48);solidBox(74.5,6.0,20.0,15.0,12.0,0.48);solidBox(64.0,9.0,20.0,6.0,6.0,0.48);}
        var k:i64=0;while k<15{
            let level= -0.24*((k+1) as f64);let x=64.0+s*(9.78-0.44*(k as f64));
            if k<14{solidBox(x,(level-3.6)*0.5,0.0,0.44,3.6+level,3.6);}
            k+=1;
        }
        standardSurface();
        material(0.08,0.28,0.33,0.23);box(64.0,0.007,12.32*s,20.82,0.014,0.155);
        box(64.0+s*10.34,0.007,0.0,0.155,0.014,24.49);
        k=0;while k<7{
            let x=49.0+(k as f64)*5.0;
            if k==3{k+=1;continue;}
            porcelain();revolve(x,0.0,16.47*s,0.65,0.445,8.46,24);solid(x,4.3,16.47*s,1.14,8.6,1.14);
            revolve(x,8.46,16.47*s,0.445,2.42,3.54,24);
            standardSurface();material(0.32,1.74,2.23,0.01);
            if s>0.0{material(2.14,0.31,1.41,0.01);}
            box(x,5.15,19.65*s,3.89,8.57,0.16);
            box(x,11.91,7.61*s,0.29,0.12,14.97);
            box(x,0.029,12.78*s,2.56,0.04,0.056);
            if k>1 && k<5{box(x,-1.45,11.953*s,1.12,0.16,0.065);}
            k+=1;
        }
        s+=2.0;
    }
    stencil("THE WATER REMEMBERS",81.61,6.78,0.0,-1.0,0.0,0.105,2);
    // The last gallery frames an eclipsed disc between blades of basalt.
    material(0.16,0.13,0.28,0.37);
    solidBox(91.0,-0.36,0.0,18.0,0.72,40.0);solidBox(100.0,7.8,0.0,0.65,16.0,40.0);
    solidBox(91.0,15.92,0.0,18.0,0.4,40.0);
    s= -1.0;while s<=1.0{
        material(0.16,0.13,0.28,0.37);if s>0.0{solidBox(91.0,7.8,20.0,18.0,16.0,0.45);}else{solidBox(83.75,7.8,-20.0,3.5,16.0,0.45);solidBox(95.25,7.8,-20.0,9.5,16.0,0.45);solidBox(88.0,10.5,-20.0,5.0,11.0,0.45);}
        var j:i64=0;while j<9{
            let z=(2.0+1.93*(j as f64))*s;let h=2.0+noise(z,3.0)*9.0;
            material(0.19,0.18,0.31,0.47);solidBox(94.0,h*0.5,z,0.88,h,0.68);
            material(1.75,0.22,2.47,0.0);box(93.43,h*0.5,z,0.059,h*0.88,0.108);
            box(90.0,0.01,z,6.92,0.02,0.071);j+=1;
        }
        s+=2.0;
    }
    material(2.78,0.71,0.112,0.0);oval(98.8,8.21,0.0,0.38,6.28,6.28,0.0,0.0,48);
    material(0.045,0.023,0.09,0.07);oval(97.84,8.28,0.0,0.52,5.87,5.87,0.0,0.0,48);
}
