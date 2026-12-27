fn energy(channel:i64)->f64{
    var i=channel;var sum:f64=0.0;
    while i<4096{let v=samples[i] as f64;sum+=v*v;i+=2;}
    return sum;
}
fn resetMixer(){
    var i:i64=0;
    while i<32{voices[i].span=0;i+=1;}
    i=0;while i<8831{reverbL[i]=0.0;i+=1;}
    i=0;while i<7159{reverbR[i]=0.0;i+=1;}
    mixed=0;voiceNext=0;filterA=0.0;filterB=0.0;randomState=479397;score=0.0;
}
fn checkMixer(){
    eyeX=0.0;eyeZ=0.0;eyeY=0.0;yaw=0.0;
    settings[8]=8;settings[9]=0;settings[10]=8;
    resetMixer();soundAt(1,2.0,0.0,0.0,1.0);renderSound(2048);
    let near=energy(1);
    if near<3.0*energy(0){finish(41);}
    resetMixer();yaw=3.14159265;soundAt(1,2.0,0.0,0.0,1.0);renderSound(2048);
    if energy(0)<3.0*energy(1){finish(42);}
    puts(cs("PASS rotated listener and stereo energy\0"));
    resetMixer();yaw=0.0;soundAt(1,19.0,0.0,0.0,1.0);renderSound(2048);
    if energy(1)>near*0.25{finish(43);}
    puts(cs("PASS distance attenuation\0"));
    resetMixer();settings[10]=0;renderSound(2048);
    if energy(0)!=0.0 || energy(1)!=0.0{finish(44);}
    settings[9]=6;renderSound(2048);if energy(1)==0.0{finish(45);}
    settings[8]=0;renderSound(2048);if energy(1)!=0.0{finish(46);}
    puts(cs("PASS isolated music, effects and master mute\0"));
    resetMixer();settings[9]=0;settings[8]=7;settings[10]=7;
    var i:i64=0;while i<32{soundAt(1+i%11,0.3,1.2,1.0,0.42);i+=1;}
    renderSound(2048);
    if voices[31].age!=2048 || reverbL[655]==0.0 || reverbR[656]==0.0{finish(47);}
    renderSound(8000);
    if mixed!=10048 || energy(1)==0.0{finish(48);}
    puts(cs("PASS 32 voices and reverb delay feedback\0"));
}
