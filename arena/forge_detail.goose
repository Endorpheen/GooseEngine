// Cooling louvers, copper conductors and bolted load plates on the inner walls.
fn ribbedCover(x:f64,z:f64,s:f64){
    let a=x-s*0.615;
    var k:i64=0;
    while k<3{
        let b=z-0.496+0.496*(k as f64);
        material(0.315,0.327,0.365,0.39);box(a,0.991,b,0.062,1.56,0.454);
        bronze();box(a-s*0.044,1.33,b,0.032,0.516,0.311);
        iron();box(a-s*0.058,1.336,b,0.026,0.449,0.244);
        var j:i64=0;while j<6{
            let u=1.149+0.073*(j as f64);
            steel();box(a-s*0.083,u,b,0.047,0.032,0.21);
            if j%2==0{ember();box(a-s*0.077,u+0.03,b,0.017,0.009,0.164);}
            j+=1;
        }
        iron();box(a-s*0.046,0.64,b,0.045,0.708,0.341);
        material(0.31,0.334,0.364,0.29);
        face(a-s*0.081,0.366,b-0.138,0.0,0.558,0.218,0.0,0.0,0.059,0.94);
        k+=1;
    }
    iron();box(a-s*0.028,1.862,z,0.112,0.16,1.523);
    var i:i64=0;while i<11{
        let b=z-0.715+(i as f64)*0.132;
        material(0.953,0.54,0.082,0.17);
        face(a-s*0.087,1.794,b,0.0,0.13,0.064,0.0,0.0,0.067,1.0);
        i+=1;
    }
    bronze();tube(a-s*0.071,2.025,z-0.71,a-s*0.071,2.025,z+0.71,0.033,10);
    i=0;while i<4{
        let b=z-0.742+(i as f64)*0.497;
        steel();box(a-s*0.045,1.0,b,0.084,1.56,0.037);
        bronze();tube(a-s*0.061,1.671,b,a-s*0.119,1.671,b,0.04,6);
        tube(a-s*0.061,0.31,b,a-s*0.119,0.31,b,0.04,6);
        i+=1;
    }
}
fn serviceDetail(){
    var side:f64= -1.0;while side<=1.0{
        ribbedCover(side*2.08,-4.18,side);ribbedCover(side*2.08,4.18,side);
        var i:i64=0;while i<5{
            let z= -10.0+5.0*(i as f64);
            var j:i64=0;while j<3{
                let x=side*(4.97+(j as f64)*0.482);
                bronze();tube(x,6.42,z-0.84,x,8.35,z-1.42,0.087,10);
                iron();tube(x,8.35,z-1.42,x,10.43,z-1.42,0.107,10);
                j+=1;
            }
            i+=1;
        }
        i=0;while i<12{
            let z= -11.2+1.98*(i as f64);
            let x=side*16.28;
            iron();box(x,8.23,z,0.59,0.58,1.96);
            bronze();box(x,8.26,z,0.675,0.68,0.089);
            steel();box(x,9.11,z,0.112,1.39,0.121);
            if i%2==0{gold();box(x,7.92,z+0.43,0.097,0.044,0.691);}
            i+=1;
        }
        side+=2.0;
    }
}
