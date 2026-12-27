struct Pair {x:f64,y:f64}
var p:Pair[512];
fn sample(i:i64)->f64{return p[i].x;}
fn main(){p[1].x=0.25;let v=sample(1);}
