// Service galleries, upper catwalks and rear turbine hall.
fn crate(x:f64,y:f64,z:f64,w:f64,h:f64,d:f64){
    iron();solidBox(x,y+h*0.5,z,w,h,d);
    var s:f64= -1.0;
    while s<=1.0{
        steel();box(x+s*(w*0.5-0.123),y+h*0.5,z,0.21,h+0.03,d+0.06);
        bronze();box(x,y+0.11+(h-0.22)*(s+1.0)*0.5,z,w+0.045,0.134,d+0.087);
        ember();box(x,y+h-0.37,z+s*(d*0.5+0.019),w*0.5,0.034,0.026);
        s+=2.0;
    }
}
fn deck(x:f64,y:f64,z:f64,w:f64,d:f64){
    steel();solidBox(x,y-0.22,z,w,0.44,d);
    iron();box(x,y-0.35,z,w+0.083,0.23,d+0.083);
    ember();box(x,y-0.12,z,w+0.04,0.033,d+0.04);
}
fn turbineHall(){
    var i:i64=0;
    while i<10{
        let x= -27.0+(i as f64)*6.0;
        steel();box(x,9.78,-18.0,0.64,0.95,11.5);
        gold();box(x,9.23,-18.0,0.125,0.09,5.75);
        i+=1;
    }
    deck(0.0,3.6,-20.3,48.0,4.6);
    deck(0.0,3.6,19.5,48.0,5.0);
    var side:f64= -1.0;
    while side<=1.0{
        pillar(side*10.0,-16.3);pillar(side*14.0,16.0);
        crate(side*3.4,0.0,-16.85,2.8,2.8,1.9);
        crate(side*13.0,3.6,-20.35,1.2,2.1,2.2);
        crate(side*16.0,0.0,13.4,2.5,2.46,2.7);
        crate(side*3.6,0.0,16.15,3.8,2.8,1.5);
        i=0;
        while i<15 {
            let h=0.24*((i+1) as f64);
            let z=12.2+0.32*(i as f64);
            steel();solidBox(side*19.0,h*0.5,z,3.1,h,0.32);
            bronze();box(side*19.0,h-0.05,z-0.166,3.1,0.061,0.023);
            i+=1;
        }
        side+=2.0;
    }
}
fn annex(){
    outerDistricts();
    steel();solidBox(0.0,-0.36,-18.0,60.0,0.72,10.0);solidBox(0.0,-0.36,18.0,60.0,0.72,10.0);

    var side:f64= -1.0;
    while side<=1.0{
        steel();solidBox(side*21.0,-0.36,0.0,18.0,0.72,26.0);

        if side<0.0{solidBox(side*30.0,5.2,0.0,0.62,10.8,46.0);}else{bathEntrance();}
        deck(side*26.85,3.6,0.0,5.7,45.2);
        // Lava crossings with inset rails.
        var end:f64= -1.0;
        while end<=1.0{
            deck(side*3.49,0.125,end*7.83,1.87,2.8);
            crate(side*2.08,0.0,end*4.18,1.21,2.19,1.62);
            crate(side*14.8,0.0,end*4.1,2.17,2.6,2.6);
            crate(side*26.23,3.6,end*3.08,2.43,2.36,1.45);
            pillar(side*20.55,end*4.23);
            var j:i64=0;
            while j<15{
                let h=0.24*((j+1) as f64);
                let x=side*(16.75+0.5*(j as f64));
                steel();solidBox(x,h*0.5,end*7.83,0.5,h,3.45);
                bronze();box(x-side*0.252,h-0.063,end*7.83,0.026,0.065,3.4);
                if j%3==0{gold();box(x-side*0.26,h-0.15,end*7.83,0.029,0.035,0.78);}
                j+=1;
            }
            steel();solidBox(side*21.5,4.1,end*12.7,4.9,8.2,0.58);
            ember();box(side*21.5,3.1,end*12.34,4.6,0.058,0.075);
            end+=2.0;
        }
        var k:i64=0;
        while k<11 {
            let z= -20.0+(k as f64)*4.0;
            steel();box(side*29.21,5.0,z,0.92,10.0,1.23);
            bronze();box(side*28.62,5.0,z,0.35,10.0,0.81);
            if side>0.0{gold();}else{material(0.028,0.94,1.77,0.02);}
            box(side*28.39,5.0,z,0.16,8.9,0.26);
            steel();box(side*21.2,9.82,z,16.1,0.84,0.61);
            ember();box(side*21.2,9.32,z,9.12,0.1,0.15);
            iron();box(side*20.8,0.009,z,16.45,0.012,0.124);
            k+=1;
        }
        if side<0.0{solid(side*29.19,5.0,0.0,1.55,10.0,46.0);}
        // Alternate lanes on both sides of the divider.
        iron();solidBox(side*18.6,3.6,0.0,5.67,7.2,0.92);
        forgeWheel(side*18.6,3.91,-0.92,1.32,0.21);
        material(3.1,0.83,0.127,0.0);sleeve(side*18.6,3.91,-0.971,0.0,0.207,0.0,24);
        var vane:i64=0;
        while vane<8{let a=(vane as f64)*0.785398+0.275;sector(side*18.6,3.91,-0.83,0.58,0.91,0.025,a,a+0.043);vane+=1;}
        if rayMode>=2{inspectionGlass(side*18.6,3.91,-1.38);}
        k=0;
        while k<12 {
            let x=side*(1.3+2.45*(k as f64));
            if portalGap(x){k+=1;continue;}
            steel();box(x,4.9,-22.58,2.29,9.8,0.2);box(x,4.9,22.58,2.29,9.8,0.2);
            ember();box(x,5.3,-22.41,0.106,9.41,0.17);box(x,5.3,22.41,0.106,9.41,0.17);
            k+=1;
        }
        side+=2.0;
    }
    turbineHall();thresholds();bathDistrict();
}
fn thresholds(){
    var side:f64= -1.0;
    while side<=1.0{
        var end:f64= -1.0;
        while end<=1.0{
            let z=8.25*end;
            var jamb:f64= -1.0;
            while jamb<=1.0{
                let b=z+2.35*jamb;
                steel();box(12.32*side,3.04,b,0.64,6.08,0.43);
                bronze();box(12.67*side,3.04,b,0.11,6.08,0.27);
                gold();box(12.75*side,3.38,b,0.078,4.76,0.081);
                var j:i64=0;
                while j<6{
                    iron();box(12.48*side,0.4+0.93*(j as f64),b,0.79,0.124,0.62);
                    j+=1;
                }
                jamb+=2.0;
            }
            steel();box(12.41*side,6.56,z,0.77,1.12,5.63);
            iron();box(12.85*side,6.56,z,0.19,0.67,4.78);
            if side>0.0{gold();}else{material(0.13,0.78,1.68,0.04);}
            box(12.99*side,6.6,z,0.1,0.105,3.91);
            var j:i64=0;
            while j<10{
                let h=0.024;
                bronze();box(side*(12.67+0.38*(j as f64)),h,z+1.79,0.21,0.034,0.43);
                bronze();box(side*(12.67+0.38*(j as f64)),h,z-1.79,0.21,0.034,0.43);
                j+=1;
            }
            end+=2.0;
        }
        steel();box(4.32*side,3.32,-13.43,0.76,6.64,0.61);
        bronze();box(4.32*side,3.32,-13.88,0.54,6.64,0.32);
        ember();box(4.32*side,3.32,-14.08,0.206,5.85,0.13);
        var i:i64=0;
        while i<10{
            let x=(i as f64)*2.33*side;
            iron();box(x,3.612,-20.3,0.056,0.019,4.59);
            bronze();box(x,3.63,-18.14,1.85,0.047,0.28);
            gold();box(x,3.65,-18.14,1.37,0.038,0.06);
            i+=1;
        }
        side+=2.0;
    }
    steel();box(0.0,6.72,-13.38,9.4,0.74,0.96);
    ember();box(0.0,6.66,-13.91,8.85,0.116,0.13);
}
fn roof(){
    iron();solidBox(0.0,12.4,33.0,60.0,0.65,20.0);solidBox(0.0,12.4,-33.0,60.0,0.65,20.0);
    iron();solidBox(0.0,11.2,0.0,24.0,0.4,26.0);
    solidBox(0.0,10.72,-18.0,60.0,0.75,10.0);solidBox(0.0,10.72,18.0,60.0,0.75,10.0);
    solidBox(21.0,10.72,0.0,18.0,0.75,26.0);solidBox(-21.0,10.72,0.0,18.0,0.75,26.0);
}
// Transmission test fixture in each turbine room. Facets are thin optical
// interfaces with a sealed bronze frame.
fn inspectionGlass(x:f64,y:f64,z:f64){
    var i:i64=0;
    while i<10{
        let a= -1.32+(i as f64)*0.264;let b=a+0.264;
        let za=0.12*a*a;let zb=0.12*b*b;
        surfaceMode= -3.0;material(0.64,0.87,0.93,0.026);
        face(x+a,y-1.6,z+za,b-a,0.0,zb-za,0.0,3.2,0.0,1.0);
        surfaceMode=0.0;
        bronze();box(x+a+0.132,y-1.61,z+za,0.268,0.084,0.13);box(x+a+0.132,y+1.61,z+za,0.268,0.084,0.13);
        i+=1;
    }
    bronze();box(x-1.33,y,z+0.21,0.078,3.3,0.17);box(x+1.33,y,z+0.21,0.078,3.3,0.17);
}
