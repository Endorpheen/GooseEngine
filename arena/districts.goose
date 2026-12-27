// North exhaust cathedral and south coolant works share two stacked routes.
fn portalGap(x:f64)->bool{
    return absf(absf(x)-8.0)<3.75 || absf(absf(x)-21.0)<3.75;
}
fn districtLight(side:f64){
    if side>0.0{material(3.21,0.59,0.054,0.0);}
    else{material(0.062,1.24,2.61,0.0);}
}
fn conduit(x:f64,y:f64,z:f64,r:f64,side:f64){
    iron();solidBox(x,y+3.0,z,r*1.57,6.0,r*1.57);
    var i:i64=0;
    while i<12{
        let a=(i as f64)*0.52359877;
        let u=x+cos(a)*r;let v=z+sin(a)*r;
        steel();box(u,y+3.1,v,0.19,6.24,0.19);
        if i%2==0{districtLight(side);box(u,y+3.08,v,0.196,4.87,0.196);}
        i+=1;
    }
    i=0;while i<5{
        let b=y+0.38+1.43*(i as f64);
        bronze();box(x,b,z,2.13*r,0.24,2.13*r);
        iron();box(x,b,z,2.18*r,0.11,2.18*r);i+=1;
    }
}
fn districtGate(side:f64,x:f64){
    let z=side*23.0;
    deck(x,3.6,z,4.6,2.1);
    var s:f64= -1.0;while s<=1.0{
        let a=x+2.64*s;
        steel();box(a,4.36,z,0.73,8.72,1.27);
        bronze();box(a,4.28,z,0.65,8.36,1.44);
        districtLight(side);box(a,4.1,z,0.096,8.0,1.48);
        s+=2.0;
    }
    steel();box(x,8.12,z,5.89,0.75,1.3);districtLight(side);
    box(x,7.99,z,4.56,0.14,1.37);
}
fn upperWalk(side:f64,sign:f64){
    let x=8.0*sign;
    deck(x,3.6,26.2*side,4.6,4.4);
    var i:i64=0;
    while i<10{
        let top=3.6+0.24*((i+1) as f64);let z=side*(28.6+0.4*(i as f64));
        steel();solidBox(x,top-0.18,z,4.56,0.36,0.4);
        districtLight(side);box(x,top-0.105,z-side*0.206,3.87,0.044,0.033);
        i+=1;
    }
    deck(21.0*sign,3.6,30.05*side,4.6,12.1);
    deck(21.0*sign,3.6,38.2*side,7.8,4.35);
    // Secondary stairs connect ground level to the outer gallery.
    i=0;while i<15{
        let top=((i+1) as f64)*0.24;let a=sign*(11.35+(i as f64)*0.4);
        steel();solidBox(a,0.5*top,side*38.1,0.4,top,3.1);
        bronze();box(a-0.205*sign,top-0.055,side*38.1,0.025,0.088,3.12);i+=1;
    }
}
fn outerDistricts(){
    var side:f64= -1.0;
    while side<=1.0{
        iron();solidBox(0.0,4.0,23.0*side,11.0,8.0,0.66);
        solidBox(0.0,9.33,23.0*side,60.0,2.66,0.66);
        solidBox(0.0,5.94,43.0*side,60.6,12.5,0.69);
        steel();solidBox(0.0,-0.41,33.0*side,60.0,0.82,20.0);
        deck(0.0,6.0,34.2*side,21.0,3.6);
        var s:f64= -1.0;
        while s<=1.0{
            iron();solidBox(14.5*s,4.0,23.0*side,8.0,8.0,0.66);
            solidBox(26.75*s,4.0,23.0*side,6.5,8.0,0.66);
            solidBox(30.0*s,6.0,33.0*side,0.64,12.4,20.1);
            districtGate(side,8.0*s);districtGate(side,21.0*s);
            upperWalk(side,s);
            // Split the service lane with two cross passages.
            steel();solidBox(14.4*s,4.26,30.75*side,1.09,8.52,6.5);
            bronze();box(14.4*s,2.9,30.75*side,1.19,0.26,6.65);
            districtLight(side);box(14.4*s,2.64,30.75*side,1.17,0.062,6.58);
            crate(4.5*s,0.0,28.6*side,2.1,2.2,1.7);
            crate(25.38*s,0.0,31.0*side,2.3,1.98,3.24);
            crate(3.61*s,6.0,34.17*side,1.6,1.25,1.8);
            conduit(10.98*s,0.0,32.02*side,1.06,side);
            conduit(24.67*s,0.0,26.68*side,1.26,side);
            var j:i64=0;while j<6{
                let a=s*(1.97+4.91*(j as f64));
                steel();box(a,5.71,42.4*side,1.19,11.53,0.76);
                bronze();box(a,6.3,41.97*side,0.74,9.5,0.36);
                districtLight(side);box(a,6.3,41.72*side,0.15,9.12,0.17);
                iron();box(a,11.42,33.0*side,1.22,0.69,18.79);
                districtLight(side);box(a,11.026,33.0*side,0.129,0.086,13.2);
                j+=1;
            }
            s+=2.0;
        }
        var k:i64=0;
        while k<15{
            let x=(k as f64)*4.0-28.0;
            bronze();box(x,0.009,33.0*side,0.053,0.018,19.5);
            k+=1;
        }
        if side>0.0{
            forgeWheel(0.0,5.1,41.15,2.82,0.39);
            conduit(0.0,0.0,37.7,1.44,side);
            surfaceMode=2.0;ember();face(-9.0,0.024,39.82,18.0,0.0,0.0,0.0,0.0,1.88,1.0);surfaceMode=0.0;
        }else{
            var b:i64= -2;while b<=2{
                let x=(b as f64)*3.95;
                conduit(x,0.0,-40.0,1.14,side);
                iron();box(x,8.68,-40.0,1.8,4.85,1.8);
                districtLight(side);box(x,8.68,-39.06,0.39,4.09,0.091);b+=1;
            }
        }
        side+=2.0;
    }
}
