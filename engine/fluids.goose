struct Reservoir {x:f64,z:f64,w:f64,d:f64,level:f64,bed:f64}
var reservoir:Reservoir;
fn overWater(x:f64,z:f64)->bool{
    return absf(x-reservoir.x)<reservoir.w && absf(z-reservoir.z)<reservoir.d;
}
fn submerged()->bool{return overWater(eyeX,eyeZ) && eyeY<reservoir.level;}
