// Wave zero is a persistent, non-hostile exploration state. The map stays
// loaded when crossing a threshold. Existing positive-wave saves still resume.
fn exploring()->bool{return active && !bossLive && waveNo==0;}
fn arrivalView(){
    eyeX=48.2;feet=0.0;eyeY=1.72;eyeZ= -6.73;yaw=1.134;pitch= -0.063;
}
fn arrivalShot()->bool{return film==1 && filmTime>=40.45;}
fn insideFinal(x:f64,z:f64)->bool{return absf(x)<11.57 && absf(z)<12.54;}
fn enterFinal(){
    if !exploring() || !insideFinal(eyeX,eyeZ){return;}
    if owns(2){armor+=30;if armor>100{armor=100;}}
    waveNo=1;waveDelay=0.06;flightTick=0.0;
    soundAt(14,eyeX,eyeY,eyeZ,0.84);
}
fn nearGate()->bool{
    return (absf(absf(eyeX)-12.0)<5.7 && absf(absf(eyeZ)-8.14)<2.57) || (eyeZ< -12.0 && eyeZ> -18.57 && absf(eyeX)<4.0);
}
fn journeyHUD(){
    if nearGate(){
        rect(497,41,606,46,0x231016);labelAt(538,54,"FINAL ARENA / CROSS TO BEGIN",3,0xff8549);
        return;
    }
    if matchTime<9.0{
        rect(442,41,716,67,0x0d1118);
        labelAt(488,51,"EXPLORE THE COMPLEX",3,0x8beada);
        labelAt(488,84,"THE FIGHT STARTS INSIDE THE CRUCIBLE",2,0xf7cb91);
    }
}
fn journeySigns(){
    // The full height of each doorway remains clear for both levels.
    var side:f64= -1.0;while side<=1.0{
        var end:f64= -1.0;while end<=1.0{
            stencil("FINAL ARENA",side*13.28,4.59,8.17*end,side,0.0,0.047,2);
            material(2.42,0.22,0.028,0.0);box(11.57*side,0.026,end*8.15,0.079,0.028,4.27);
            end+=2.0;
        }
        side+=2.0;
    }
    stencil("FINAL ARENA",0.0,5.74,-13.97,0.0,-1.0,0.072,2);
    material(2.42,0.22,0.028,0.0);box(0.0,0.038,-12.54,7.89,0.029,0.079);
    stencil("CIRCUS",64.0,10.43,-19.31,0.0,1.0,0.071,2);
    stencil("EXIT TO FOUNDRY",46.76,7.12,-10.0,1.0,0.0,0.061,0);
    stencil("EXIT TO FOUNDRY",46.76,7.12,10.0,1.0,0.0,0.061,0);
}
