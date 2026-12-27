// Look along two deck edges and down at the central upper bridge.
var floorCheck:i64=0;
var floorMarker:bool=false;
fn floorCamera(id:i64){
    if id==1{eyeX= -0.5;eyeZ= -21.7;eyeY=5.32;yaw=0.0;pitch= -0.54;}
    if id==2{eyeX=26.3;eyeZ= -7.84;eyeY=5.32;yaw= -1.570796;pitch= -0.68;}
    if id==3{eyeX=0.0;eyeZ=35.55;eyeY=7.72;yaw=3.14159265;pitch= -0.91;}
    if id==4{eyeX=16.48;eyeZ= -19.94;eyeY=5.32;yaw= -1.31;pitch= -0.76;}
    if id==5{eyeX= -7.88;eyeZ= -21.71;eyeY=5.32;yaw=0.0;pitch= -0.5;}
    if id==6{eyeX= -8.13;eyeZ=33.89;eyeY=7.72;yaw= -1.51;pitch= -0.68;}
}
fn markerGeometry(){
    if !floorMarker{return;}
    material(4.0,0.02,4.0,0.0);
    if floorCheck==1{box(-0.5,2.4,-19.35,6.6,0.26,1.71);}
    if floorCheck==2{box(26.0,2.4,-7.84,2.7,0.26,6.0);}
    if floorCheck==3{box(0.0,5.0,34.2,6.0,0.26,2.3);}
    if floorCheck==4{box(14.9,2.6,-19.99,4.3,0.26,3.8);}
    if floorCheck==5{box(-7.88,3.54,-17.5,5.6,0.10,0.05);}
    if floorCheck==6{box(-10.92,5.91,33.89,0.05,0.155,4.0);}
}
