struct Position {x:f64,y:f64,z:f64}
fn store(points:Position[:],index:i64,p:Position){
    points[index]=p;
}
fn main(){
    var points:Position[12];
    store(points[..],0,Position{x:1.0,y:2.0,z:3.0});
}
