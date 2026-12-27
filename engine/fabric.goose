// Fixed 11 by 7 fabric lattice, pinned down the hoist. The transverse wave
// equation couples warp, weft and shear neighbors. Damp the velocity, not position.
var clothZ:f64[1540];var clothSpeed:f64[1540];var clothClock:f64=0.0;
fn fabricTick(t:f64){
    var elapsed=clamp(t-clothClock,0.0,0.08);clothClock=t;
    while elapsed>0.000001{
        let dt=minf(elapsed,0.009);elapsed-=dt;
        var k:i64=0;while k<20{
            let start=k*77;let gust=t*5.7+(k as f64)*0.73;
            var j:i64=0;while j<7{
                var i:i64=1;while i<11{
                    let u=start+i+j*11;let here=clothZ[..][u];var next=here;if i<10{next=clothZ[..][u+1];}
                    let horizontal=clothZ[..][u-1]+next-2.0*here;
                    var vertical:f64=0.0;var shear:f64=0.0;
                    if j>0{vertical+=clothZ[..][u-11]-here;shear+=clothZ[..][u-12]-here;}
                    if j<6{vertical+=clothZ[..][u+11]-here;shear+=clothZ[..][u+10]-here;}
                    let phase=gust-(i as f64)*0.73+0.319*(j as f64);
                    let wind=14.62*sin(phase)+5.71*cos(phase*1.83-t*3.0);
                    let force=136.0*horizontal+57.0*vertical+12.0*shear+wind-4.83*clothSpeed[..][u]-7.3*here;
                    clothSpeed[u]=clothSpeed[..][u]+dt*force;i+=1;
                }
                j+=1;
            }
            var i:i64=1;while i<77{let u=start+i;clothZ[u]=clothZ[..][u]+clothSpeed[..][u]*dt;i+=1;}
            k+=1;
        }
    }
}
fn clothPose(flag:i64,wave:f64){
    var j:i64=0;while j<7{
        var i:i64=0;var span:f64=0.0;
        while i<=10{
            let u=j*11+i;let depth=clothZ[..][flag*77+u];
            if i>0{
                let dz=depth-clothZ[..][flag*77+u-1];
                span+=sqrt(maxf(0.001,0.0324-dz*dz));
            }
            let f=(i as f64)*0.1;let y=1.13+0.18*(j as f64);
            let sag= -0.158*f*f+0.046*f*wave-0.053*f*absf(depth);
            poseJoint(1+u,0,joint(f*1.8,y,0.0),joint(span-f*1.8,sag,depth),0.0,0.0,0.0,1.0,1.0);i+=1;
        }
        j+=1;
    }
}
