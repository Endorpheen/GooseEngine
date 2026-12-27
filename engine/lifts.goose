// Kinematic decks with dwell time at each endpoint. Keep a descending deck
// clear of the capsule and carry a grounded rider before gravity integration.
var liftIDs:i64[8];
var liftClock:f64[8];
var liftStop:f64[8];
var liftCount:i64=0;
fn liftHeight(i:i64)->f64{
    let high=liftStop[..][i];let travel=high/2.25;let cycle=4.8+2.0*travel;
    let clock=liftClock[..][i];let t=clock-floor(clock/cycle)*cycle;
    var u=clamp((t-2.4)/travel,0.0,1.0);
    if t>travel+4.8{u=clamp((cycle-t)/travel,0.0,1.0);}
    return high*u*u*(3.0-2.0*u);
}
fn registerLift(x:f64,z:f64,high:f64){
    let i=liftCount;liftIDs[i]=total;liftStop[i]=high;liftCount+=1;
    solid(x,liftHeight(i)-0.125,z,2.64,0.25,2.64);
}
fn moveLifts(dt:f64){
    var i:i64=0;
    while i<liftCount{
        let id=liftIDs[..][i];let prev=solids[..][id].y+0.125;
        let inside=overlaps(id,eyeX,eyeZ,0.28);
        let riding=inside && grounded && absf(feet-prev)<0.012;
        liftClock[i]+=dt;let next=liftHeight(i);
        if inside && !riding && feet<prev-0.01 && next<prev && next<feet+2.14{
            liftClock[i]-=dt;
        }else{
            solids[id].y=next-0.125;
            if riding{feet+=next-prev;eyeY=feet+1.72;}
            if riding && prev!=next && (next==0.0 || next==liftStop[..][i]){soundAt(6,eyeX,next,eyeZ,1.32);}
        }
        i+=1;
    }
}
