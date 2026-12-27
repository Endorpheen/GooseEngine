// Read-only PCM stays in the ELF. The mixer preloads all 15 clips into its
// own fixed array. The synchronous fallback retains one complete clip.
extern fn fseek(file:i64,offset:i64,origin:i32)->i32;
extern fn snd_pcm_drop(handle:i64)->i32;
extern fn snd_pcm_prepare(handle:i64)->i32;
var cuePCM:i16[114688];var loadedCue:i64= -1;
var offsets:i64[19];
var narration:f64[8192];
var echoes:f64[5053];
var echoCursor:i64=0;
var voiceCursor:f64=0.0;
var spoken:i64=0;
var voiceLine:i64= -1;
var duck:f64=1.0;
fn openBank(){
    let f=fopen(cs("/proc/self/exe\0"),cs("rb\0"));
    if f==0{finish(141);}
    if fseek(f,-152,2)!=0 || fread(unsafe_c_bits(unsafe_c_address<c_ptr<i64>>(offsets[0])) as i64,8,19,f)!=19 || offsets[18]!=0x475343564f494345{finish(142);}
    let length=offsets[17]-offsets[0];
    if length<=0 || length>2949120 || length%2!=0{finish(143);}
    var i:i64=0;while i<17{
        let bytes=offsets[..][i+1]-offsets[..][i];
        if bytes<=0 || bytes%2!=0 || bytes>229376{finish(144);}i+=1;
    }
    fclose(f);loadedCue= -1;loadCue(0);
}
fn loadCue(line:i64){
    if loadedCue==line{return;}
    let f=fopen(cs("/proc/self/exe\0"),cs("rb\0"));if f==0{finish(141);}
    let n=(offsets[..][line+1]-offsets[..][line])/2;
    if fseek(f,offsets[..][line],0)!=0 || fread(unsafe_c_bits(unsafe_c_address<c_ptr<i16>>(cuePCM[0])) as i64,2,n,f)!=n{finish(145);}
    fclose(f);loadedCue=line;
}
fn silenceVoice(){
    mixStart=now();voiceCursor=0.0;voiceLine= -1;duck=1.0;echoCursor=0;
    var i:i64=0;while i<echoes.len{echoes[i]=0.0;i+=1;}
    if pcm!=0{snd_pcm_drop(pcm);snd_pcm_prepare(pcm);pendingFrames=0;}
}
fn voiceBlock(frames:i64,tracks:const i16[:]){
    var clear:i64=0;while clear<frames{narration[clear]=0.0;clear+=1;}
    if loadedCue<0 || film==0 || settings[23]==0{return;}
    // Align block intervals to the camera clock. Keep phase continuous for
    // normal jitter and resynchronize after stalls instead of queuing lines.
    let seconds=(frames as f64)/48000.0;
    let drift=filmTime-(voiceCursor+seconds);
    if absf(drift)>0.052{voiceCursor=maxf(0.0,filmTime-seconds);}
    let line=lineAt(film,voiceCursor);
    if line!=voiceLine{voiceLine=line;if line>=0{spoken+=1;}}
    if line>=0{
        var start=(offsets[..][line]-offsets[0])/2;
        if tracks.len==0{loadCue(line);start=0;}
        let count=(offsets[..][line+1]-offsets[..][line])/2;
        let rate=22050.0*lineSpeed(line);
        let location=maxf(0.0,voiceCursor-cueStart(line))*rate;
        let index=location as i64;
        if index+1<count{
            if tracks.len==0{decodeVoice(cuePCM[index..count],line,frames,location,index,rate);}
            else{decodeVoice(tracks[start+index..start+count],line,frames,location,index,rate);}
        }
    }
    voiceCursor+=seconds;
}
fn voiceSampleAt(i:i64)->f64{
    let clean=narration[..][i];
    let wet=echoes[..][echoCursor];
    var decay:f64=0.095;
    if film==3 || (film==1 && voiceCursor>12.5){decay=0.29;}
    echoes[echoCursor]=clean+wet*decay;
    echoCursor=(echoCursor+1)%5053;
    let voice=(clean+wet*decay*0.52)*(settings[23] as f64)*0.237;
    if absf(voice)>0.027{duck+=0.012*(0.37-duck);}else{duck+=0.000093*(1.0-duck);}
    return voice;
}
fn decodeVoice(decoded:const i16[:],line:i64,frames:i64,location:f64,index:i64,rate:f64){
    let size=decoded.len;var p=location-(index as f64);
    let fear=film==3 || (film==1 && line>=3);
    var i:i64=0;
    while i<frames{
        let base=p as i64;if base+1>=size{break;}
        let alpha=p-(base as f64);
        let raw=((decoded[base] as f64)*(1.0-alpha)+(decoded[base+1] as f64)*alpha)/32768.0;
        let t=voiceCursor+(i as f64)/48000.0;
        var tremor:f64=1.0;
        if fear{tremor=1.0+0.07*sin(33.0*t+1.6*sin(t*4.32));}
        narration[i]=raw*tremor;
        p+=rate/48000.0;i+=1;
    }
}
