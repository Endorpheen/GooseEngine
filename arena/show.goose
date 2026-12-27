// Three measured bands drive the next frame, never a buffer being mixed.
var bassEnergy:f64=0.0;var reedEnergy:f64=0.0;var hissEnergy:f64=0.0;
var slowPole:f64=0.0;var fastPole:f64=0.0;var showClock:f64=0.0;
var showBass:f64=0.0;var showMid:f64=0.0;var showAir:f64=0.0;
var stageLimit:i64=0;var peakLights:i64=0;
fn calliope(t:f64)->f64{
    let beat=t/0.6;let tick=floor(beat);let phase=beat-tick;
    let note=(tick as i64)%12;
    var hz:f64=196.0;
    if note==1 || note==9{hz=246.94;}if note==2 || note==5{hz=293.665;}
    if note==3 || note==8{hz=207.652;}if note==4 || note==10{hz=233.082;}
    if note==6{hz=155.56;}if note==7{hz=329.628;}if note==11{hz=184.997;}
    let wobble=sin(t*4.86)*0.093+sin(28.0*t)*0.024;
    let angle=phase*3.769911184*hz+5.0*wobble;
    let swell=minf(1.0,phase*46.0)*minf(1.0,(1.0-phase)*9.2);
    let voice=swell*(sin(angle)+0.48*sin(angle*1.012)+0.22*sin(angle*3.0))/(1.0+phase*2.7);
    var downbeat:f64=0.52;if note%3==0{downbeat=1.0;}
    let bass=sin(phase*(143.0+89.0/(1.0+phase*19.0)))*downbeat/(1.0+phase*11.0);
    let hiss=sin(phase*13227.4+3.1*sin(phase*10617.0))*swell/(1.0+phase*52.0);
    return 0.18*voice+0.36*bass+0.16*hiss;
}
fn analyzeMusic(value:f64){
    slowPole+=0.019*(value-slowPole);fastPole+=0.241*(value-fastPole);
    let mid=fastPole-slowPole;let high=value-fastPole;
    bassEnergy+=0.00094*(slowPole*slowPole-bassEnergy);
    reedEnergy+=0.0015*(mid*mid-reedEnergy);
    hissEnergy+=0.002*(high*high-hissEnergy);
}
fn prepareShow(t:f64){
    lightCount=0;if eyeX<38.0 || eyeZ> -14.0 || film!=0{return;}
    var time=t;
    if mixed>0{time=(mixed as f64)/48000.0;}
    else{
        var k:i64=0;while k<1600{analyzeMusic(calliope(time+((k-1600) as f64)/48000.0));k+=1;}
    }
    showClock=time;showBass=sat01(sqrt(maxf(0.0,bassEnergy))*6.89);
    showMid=sat01(sqrt(maxf(0.0,reedEnergy))*9.1);showAir=sat01(sqrt(maxf(0.0,hissEnergy))*65.0);
    lightCount=32<<settings[26];if stageLimit!=0{lightCount=stageLimit;}
    if lightCount>peakLights{peakLights=lightCount;}
    let pulse=time*3.490658504;let beat=0.5+0.5*sin(pulse-0.7);
    var level=0.74+0.26*showBass;
    if settings[25]!=0{level*=1.0+1.81*showAir*showAir;}
    var i:i64=0;while i<256{
        let j=(i*89+119)%256;
        let x=64.0+((j%16) as f64-7.5)*2.5;
        let z= -41.0+((j/16) as f64-7.5)*2.5;
        let angle=time*(0.47+noise(i as f64,1.3)*0.67)+2.399963*(i as f64)+0.45*showMid;
        let u=sin(angle);let v=cos(angle);let turn=angle+0.47*beat;
        let hue=angle*0.54+showBass*0.76;
        let rgb=joint(0.57+0.52*sin(hue),0.36+0.31*sin(hue+2.16),0.45+0.43*cos(hue*1.46));
        var width=0.111+0.039*showBass;var kind:i64=i%4;
        if kind==1{width=0.013+0.014*showAir;}
        var energy=level*(1.97+showMid*1.92);
        if i>=lightCount-2{energy=0.0;}
        let y=7.55+0.31*sin(angle*0.32);
        placeProjector(j,joint(x+0.22*u,y,z+0.22*v),joint(0.19*sin(turn),-1.0,0.19*cos(turn)),rgb,width,energy,kind,turn);
        i+=1;
    }
    i=0;while i<2{
        let s=2.0*(i as f64)-1.0;
        let a=time*0.64+3.142*(i as f64)+0.48*showMid;
        let pos=joint(64.0+5.31*s,11.67,-41.0-2.27*s);
        let target=joint(64.0+cos(a)*3.68,0.0,-41.0+sin(a)*3.68);
        var color=joint(1.0,0.34+0.18*beat,0.182);if i==1{color=joint(0.266,0.513,1.0);}
        let d=vectorTo(pos,target);
        placeProjector(256+i,pos,joint(d.x/pos.y,-1.0,d.z/pos.y),color,0.296+0.088*beat,level*(7.1+4.0*showBass),i*2,a);i+=1;
    }
}
