var immersedL:f64=0.0;var immersedR:f64=0.0;
// Stereo PCM mixer, 48 kHz. ALSA is used only as the output device.
extern fn snd_pcm_open(out:i64,name:i64,stream:i32,mode:i32)->i32;
extern fn snd_pcm_set_params(p:i64,format:i32,access:i32,ch:i32,rate:i32,resample:i32,latency:i32)->i32;
extern fn snd_pcm_writei(p:i64,data:i64,n:i64)->i64;
extern fn snd_pcm_recover(p:i64,err:i32,silent:i32)->i32;
extern fn snd_pcm_close(p:i64)->i32;
struct Voice {kind:i64,x:f64,y:f64,z:f64,volume:f64,age:i64,span:i64,l:f64,r:f64}
var voices:Voice[32];
var voiceNext:i64=0;
var samples:i16[16384];
var reverbL:f64[8831];
var reverbR:f64[7159];
var mixed:i64=0;
var randomState:u32=479397;
var pcm:i64=0;
var delaySlot:i64=0;
var recordAudio:i64=0;
var score:f64=0.0;
var filterA:f64=0.0;
var filterB:f64=0.0;
var pendingAudio:i16[32768];
var pendingFrames:i64=0;
var lostFrames:i64=0;
var intensity:f64=0.0;
var audioWritten:i64=0;
var mixStart:f64=0.0;
fn openSound(){
    delaySlot=record(0);
    var name=getenv(cs("GOOSE_AUDIO\0"));
    if name==0{name=cs("default\0");}
    if option("GOOSE_MUTE\0",0)==0 && snd_pcm_open(addr(delaySlot),name,0,1)==0{
        pcm=read64(delaySlot);
        if snd_pcm_set_params(pcm,2,3,2,48000,1,96000)!=0{snd_pcm_close(pcm);pcm=0;}
    }
    let path=getenv(cs("GOOSE_RECORD\0"));
    if path!=0 {recordAudio=fopen(path,cs("wb\0"));}
    if pcm==0{puts(cs("No ALSA sink\0"));}else{puts(cs("ALSA stereo 48000\0"));}
    mixStart=now();
}
fn soundAt(kind:i64,x:f64,y:f64,z:f64,gain:f64){
    var span:i64=12000;
    if kind==1 {span=22200;}
    if kind==2 || kind==8{span=59000;}
    if kind==3 || kind==4 {span=8600;}
    if kind==7 {span=21120;}
    if kind==9 {span=4700;}
    if kind==11 {span=29000;}
    if kind==18{span=24000;}if kind==19{span=6100;}if kind==20{span=31500;}if kind==21{span=48000;}
    if kind>=25 && kind<=30{span=67200;}
    if kind==33{span=146000;}if kind==31{span=108000;}if kind==32{span=43000;}
    if kind==23{span=22600;}if kind==24{span=86000;}
    if kind==22{span=92000;}
    if kind==15{span=15840;}if kind==16{span=21300;}
    if kind==12{span=33600;}if kind==13{span=20600;}
    let i=voiceNext;voiceNext=(voiceNext+1)%32;
    voices[i]=Voice{kind:kind,x:x,y:y,z:z,volume:gain,age:0,span:span,l:0.0,r:0.0};
}
fn noiseSample()->f64{
    randomState=randomState*1664525+1013904223;
    return (randomState as f64)*0.0000000004656612873-1.0;
}
fn voiceSample(k:i64,t:f64,p:f64,n:f64)->f64{
    let e=(1.0-p)*(1.0-p);
    if k==1{return e*(0.62*sin(410.0*t+22.0*sin(39.0*t))+0.55*sin(9400.0*t/(1.0+47.0*t))+n*0.68/(1.0+62.0*t));}
    if k==2{return e*(sin(207.0*t+13.0*sin(18.0*t))+0.9*filterA+0.38*n/(1.0+13.0*t));}
    if k==3{return e*(0.4*n+0.62*sin(614.0*t/(1.0+3.0*t)));}
    if k==4{return e*(0.25*n+0.45*sin(1465.0*t)+0.23*sin(2581.0*t)+0.26*sin(4683.0*t));}
    if k==5{return e*(filterA+0.2*sin(720.0*t+1600.0*t*t));}
    if k==6{return e*(0.7*sin(486.0*t/(1.0+5.0*t))+0.5*filterA);}
    if k==7{return 1.8*filterA*sin(3.14159265*p)*e;}
    if k==8{
        let a=612.0*t+72.0*sin(5.5*t)+0.8*sin(104.0*t);
        return (sin(a)+0.45*sin(a*2.013)+0.24*sin(a*4.08)+0.65*filterA)*sin(3.14159265*p)*(1.0-p);
    }
    if k==9{return e*(sin(4300.0*t)+0.34*sin(7600.0*t));}
    if k==10{return e*(sin(1800.0*t+39.0*sin(44.0*t))+0.41*n);}
    if k==17{return e*(0.6*sin(4260.0*t)+0.52*sin(6390.0*t)+0.21*sin(780.0*t));}
    if k==18{return e*(0.78*n+sin(416.0*t+26.0*sin(16.0*t))+0.46*filterA);}
    if k==19{return e*(0.64*n+0.44*sin(6300.0*t+4.0*sin(t*410.0))+0.64*sin(1220.0*t));}
    if k==20{return e*(sin(274.0*t+48.0*sin(t*11.0))+0.82*filterB+0.72*n/(1.0+20.0*t));}
    if k==21{return e*(0.83*sin(1140.0*t/(1.0+6.0*t))+0.49*sin(4570.0*t-1850.0*t*t)+sin(184.0*t)+0.4*filterA);}
    if k>=25 && k<=30{
        let shape=(k-25) as f64;let f=176.0+shape*69.0;let motion=sin(p*3.141592654);
        let knock=sin(t*245.0+12.0*filterB)/(1.0+t*39.0);
        let scrape=filterA*(0.62+0.28*sin(t*f*0.071))+0.37*sin(f*t+21.0*motion+0.43*sin(92.0*t));
        if k>=29{return motion*(0.67*sin(t*f+33.0*sin(t*4.9))+0.36*filterB);}
        return 0.79*knock+motion*(0.48*scrape+0.43*filterB);
    }
    if k==33{return e*(0.78*sin(177.0*t+26.0*sin(t*4.3))+1.68*filterB+0.82*filterA*maxf(0.0,sin(t*7.37)));}
    if k==31{return sin(3.14159265*p)*(0.71*sin(198.0*t+18.0*sin(t*6.4))+0.55*sin(352.7*t+27.0*sin(4.0*t))+0.37*filterB);}
    if k==32{return e*(0.79*sin(t*184.0+31.0*(1.0-e))+1.16*filterB+0.36*filterA);}
    if k==23{return e*(0.78*filterA+0.28*n*sin(t*53.0)+0.4*sin(1320.0*t+5900.0*t*t+10.0*sin(t*28.0)));}
    if k==24{return sin(3.14159265*p)*(0.35*sin(374.0*t+12.0*sin(t*8.0))+0.31*sin(381.0*t+0.4*sin(t*36.0))+0.21*sin(2310.0*t-336.0*t*t+16.0*sin(t*12.0))+0.35*filterB);}
    if k==22{return sin(3.14159265*p)*(0.51*sin(187.0*t+26.0*sin(t*5.1))+0.41*sin(173.0*t)+0.28*filterA+0.14*sin(1120.0*t+870.0*t*t));}
    if k==15{let chirp=6760.0*t+262.0*sin(13.3*t)+6.0*sin(156.0*t);return (sin(chirp)+0.26*sin(2.07*chirp)+n*0.13)*sin(3.14159265*p)*0.54;}
    if k==16{return e*(0.39*sin(12430.0*t/(1.0+8.0*t))+0.55*filterA);}
    if k==12{return sin(960.0*t+5930.0*t*t)*sin(3.14159265*p)*0.66;}
    if k==13{return e*(0.62*sin(4100.0*t+14.0*sin(149.0*t))+sin(277.0*t)+0.4*n);}
    if k==14{return e*(sin(1980.0*t)+0.59*sin(2970.0*t));}
    if k==11{return e*(sin(580.0*t+32.0*sin(7.0*t))+0.58*filterA);}
    return e*n;
}
fn renderSound(frames:i64){
    if (film!=0 || speechCue>=17) && settings[23]>0{voiceBlock(frames,cuePCM[..0]);}
    if film==0 && eyeX>42.0 && eyeZ>16.0{loadCue(15);}
    if film==0 && eyeX>42.0 && eyeZ< -16.0{loadCue(16);}
    mixPreparedSound(frames,cuePCM[..]);
}
fn mixPreparedSound(frames:i64,tracks:const i16[:]){
    let belowSurface=submerged();
    let chantLevel=clamp((eyeZ-16.0)*0.111,0.0,1.0)*clamp((eyeX-42.0)*0.1,0.0,1.0);
    let tentLevel=clamp((-eyeZ-16.0)*0.103,0.0,1.0)*clamp((eyeX-42.0)*0.1,0.0,1.0);
    let panTent=clamp(((64.0-eyeX)*cos(yaw)-(-41.0-eyeZ)*sin(yaw))*0.073,-1.0,1.0);
    let voiced=(film!=0 || speechCue>=17) && settings[23]>0;
    var activeIDs:i64[32];var playing:i64=0;
    var poolVoices=voices[..];
    var j:i64=0;
    let cy=cos(yaw);let sy=sin(yaw);
    while j<32{
        if poolVoices[j].age<poolVoices[j].span{
            activeIDs[playing]=j;playing+=1;
            let dx=poolVoices[j].x-eyeX;let dy=poolVoices[j].y-eyeY;let dz=poolVoices[j].z-eyeZ;
            let dist=sqrt(dx*dx+dy*dy+dz*dz+0.18);
            let pan=(dx*cy-dz*sy)/dist;
            let gain=poolVoices[j].volume/(1.0+0.12*dist+0.025*dist*dist);
            voices[j].l=gain*sqrt(0.5-0.47*pan);voices[j].r=gain*sqrt(0.5+0.47*pan);
        }
        j+=1;
    }
    let master=(settings[8] as f64)*0.083;let fx=(settings[10] as f64)*0.082;let music=(settings[9] as f64)*0.1;
    let lavaL=1.0/(1.0+absf(eyeX+3.5));let lavaR=1.0/(1.0+absf(eyeX-3.5));
    var i:i64=0;
    while i<frames{
        let t=(mixed as f64)/48000.0;
        let n=noiseSample();
        filterA=filterA*0.845+n*0.155;filterB=filterB*0.987+filterA*0.013;
        let hum=0.035*sin(278.0*t+0.35*sin(2.4*t))+0.026*sin(567.0*t)+0.33*filterB;
        let crack=0.15*filterA+0.12*sin(510.0*t+27.0*sin(12.0*t))*filterA;
        var fire=crack;
        if n>0.996{fire+=0.12;}
        var left=hum+fire*(0.27+lavaL);var right=hum+fire*(0.27+lavaR);
        j=0;
        while j<playing{
            let id=activeIDs[j];
            if poolVoices[id].age<poolVoices[id].span{
                let a=poolVoices[id].age as f64;
                let sample=voiceSample(poolVoices[id].kind,a/48000.0,a/(poolVoices[id].span as f64),n);
                left+=sample*poolVoices[id].l;right+=sample*poolVoices[id].r;voices[id].age=poolVoices[id].age+1;
            }
            j+=1;
        }
        let a=mixed%8831;let b=mixed%7159;
        let l=reverbL[..][a];let r=reverbR[..][b];
        reverbL[a]=left*0.32+r*0.63;reverbR[b]=right*0.34+l*0.59;
        // Evolving harmonic bed, coupled to combat intensity.
        let pulse=(mixed%38400) as f64/38400.0;
        let chord=(mixed/153600)%4;
        var root:f64=230.62;
        if chord==1{root=274.26;}if chord==2{root=205.46;}if chord==3{root=217.68;}
        score+=root/48000.0;if score>6.283185307{score-=6.283185307;}
        let drone=sin(score)+0.48*sin(score*3.0+0.53*sin(t*0.71))+0.22*sin(score*5.0);
        let beat=sin(264.0*pulse+5.0*sin(43.0*pulse))/(1.0+39.0*pulse);
        let anvil=filterA*sin(1950.0*t+0.33*sin(t*467.0))/(1.0+21.0*absf(pulse-0.54));
        let rush=sin(score*7.0+0.18*sin(t*18.0))*sin(t*0.92);
        let mood=music*(0.164*drone+(0.25+0.18*intensity)*beat+0.054*sin(t*690.7+sin(t*0.43))+intensity*(0.31*anvil+0.053*rush));
        var dialogue:f64=0.0;var bed:f64=1.0;
        if voiced{dialogue=voiceSampleAt(i);bed=duck;}
        if film==0 && chantLevel>0.0{
            let calls=chorus(tracks,mixed,chantLevel);left+=calls.x;right+=calls.z;
        }
        if film==0 && tentLevel>0.0{
            let calls=ringAudio(tracks,mixed,t,tentLevel,panTent);left+=calls.x;right+=calls.z;
        }
        if eyeZ>60.0 && film==0{
            let air=filterA*(0.097*absf(breeze)+0.114*rainRate)+0.099*filterB*storm;
            left+=air+0.013*rainRate*sin(t*17903.0+filterA*72.0);right+=air+0.013*rainRate*sin(t*14761.2+filterA*91.0);
        }
        var outL=master*(bed*(fx*(left+l)+mood)+dialogue);var outR=master*(bed*(fx*(right+r)+mood)+dialogue);
        if belowSurface{
            immersedL+=0.077*(outL-immersedL);immersedR+=0.077*(outR-immersedR);
            let rumble=master*fx*(0.073*filterB+0.028*sin(t*278.0+sin(t*3.1)));
            outL=immersedL+rumble;outR=immersedR+rumble;
        }else{immersedL=outL;immersedR=outR;}
        samples[2*i]=(outL*32000.0/(1.0+absf(outL))) as i16;
        samples[2*i+1]=(outR*32000.0/(1.0+absf(outR))) as i16;
        mixed+=1;i+=1;
    }
    let dataPtr=unsafe_c_bits(unsafe_c_address<c_ptr<i16>>(samples[0])) as i64;
    if recordAudio!=0{fwrite(dataPtr,4,frames,recordAudio);}
    if pcm!=0{
        let ptr=unsafe_c_bits(unsafe_c_address<c_ptr<i16>>(pendingAudio[0])) as i64;
        if pendingFrames+frames>16384{lostFrames+=pendingFrames;pendingFrames=0;}
        var q:i64=0;while q<frames*2{pendingAudio[pendingFrames*2+q]=samples[..][q];q+=1;}
        pendingFrames+=frames;
        let wrote=snd_pcm_writei(pcm,ptr,pendingFrames);
        if wrote<0 && wrote!= -11 {snd_pcm_recover(pcm,wrote as i32,1);}
        if wrote>0{
            audioWritten+=wrote;pendingFrames-=wrote;
            q=0;while q<pendingFrames*2{pendingAudio[q]=pendingAudio[..][q+wrote*2];q+=1;}
        }
    }
}
fn audioTick(){
    if pcm==0 && recordAudio==0{return;}
    let clock=now();
    var n=((clock-mixStart)*48000.0) as i64;
    if n<256{return;}
    mixStart+=(n as f64)/48000.0;
    if n>6144{n=6144;mixStart=clock;}
    if mixed==0 && film==0{n+=1800;}
    submitMix(n);
}
fn closeSound(){
    if pcm!=0{snd_pcm_close(pcm);}
    if recordAudio!=0{fclose(recordAudio);}
    logNum("ALSA frames %ld\n\0",audioWritten);
    logNum("Dropped frames %ld\n\0",lostFrames);
}
fn chorus(tracks:const i16[:],clock:i64,level:f64)->Joint{
    let samples=(offsets[..][16]-offsets[..][15])/2;
    var start=(offsets[..][15]-offsets[0])/2;if tracks.len==114688{start=0;}
    let time=clock%307200;var l:f64=0.0;var r:f64=0.0;
    var i:i64=0;while i<7{
        let at=((time-i*1143) as f64)*(0.401+0.013*(i as f64));
        let j=at as i64;
        if at>=0.0 && j+1<samples{
            let u=at-(j as f64);let value=((tracks[start+j] as f64)*(1.0-u)+(tracks[start+j+1] as f64)*u)/32768.0;
            let pan=(i as f64)/6.0;l+=value*(1.0-0.66*pan);r+=value*(0.34+0.66*pan);
        }
        i+=1;
    }
    return joint(l*level*0.52,0.0,r*level*0.52);
}
fn ringAudio(tracks:const i16[:],clock:i64,t:f64,level:f64,pan:f64)->Joint{
    let samples=(offsets[..][17]-offsets[..][16])/2;var base=(offsets[..][16]-offsets[0])/2;
    if tracks.len==114688{base=0;}
    let ph=clock%331200;let tick=(ph as f64)*0.361;let k=tick as i64;
    var hiss:f64=0.0;if k+1<samples{
        let f=tick-(k as f64);let value=tracks[base+k] as f64;let slope=(tracks[base+k+1] as f64)-value;
        hiss=(0.24*value+2.35*slope+f*slope+absf(value)*filterA*0.85)/32768.0;
    }
    let air=sin(233.106*t+2.41*sin(0.94*t))+0.44*sin(241.63*t);
    let wobble=sin(t*0.82)+sin(t*3.59)*0.45;
    let reed=sin(2211.0*t+31.0*wobble+0.74*sin(t*34.7))+0.51*sin(2187.0*t-16.0*wobble);
    let pipes=calliope(t);analyzeMusic(pipes);
    let bell=0.061*reed*maxf(0.0,sin(t*2.39+0.61*sin(t*0.79)))+0.117*air+pipes;
    let shadow=sin(t*1.25-yaw);let sweep=0.81*shadow;
    return joint(level*(bell*(1.0-0.58*pan)+hiss*(1.0-sweep)),0.0,level*(bell*(1.0+0.58*pan)+hiss*(1.0+sweep)));
}
