// Read-only PCM stays in the ELF. The mixer preloads all 15 clips into its
// own fixed array. The synchronous fallback retains one complete clip.
extern fn fseek(file:i64,offset:i64,origin:i32)->i32;
extern fn snd_pcm_drop(handle:i64)->i32;
extern fn snd_pcm_prepare(handle:i64)->i32;
var cuePCM:i16[114688];var loadedCue:i64= -1;
var offsets:i64[54];
var narration:f64[8192];
var echoes:f64[5053];
var echoCursor:i64=0;
var voiceFrame:i64=0;var voiceBlockStart:i64=0;
var spoken:i64=0;
var voiceLine:i64= -1;
var duck:f64=1.0;
fn openBank(){
    let f=fopen(cs("/proc/self/exe\0"),cs("rb\0"));
    if f==0{finish(141);}
    if fseek(f,-432,2)!=0 || fread(unsafe_c_bits(unsafe_c_address<c_ptr<i64>>(offsets[0])) as i64,8,54,f)!=54 || offsets[53]!=0x475343564f494345{finish(142);}
    let length=offsets[17]-offsets[0];
    if length<=0 || length>2949120 || length%2!=0{finish(143);}
    var i:i64=0;while i<52{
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
    mixStart=now();voiceFrame=0;voiceBlockStart=0;voiceLine= -1;resetVoiceDelay();
    pendingFrames=0;if pcm!=0{snd_pcm_drop(pcm);snd_pcm_prepare(pcm);}
}
fn resetVoiceDelay(){
    duck=1.0;echoCursor=0;
    var i:i64=0;while i<echoes.len{echoes[i]=0.0;i+=1;}
}
fn voiceSampleAt(i:i64)->f64{
    let clean=narration[..][i];
    let wet=echoes[..][echoCursor];
    var decay:f64=0.095;
    if film==3 || (film==1 && voiceBlockStart+i>=600000){decay=0.29;}
    echoes[echoCursor]=clean+wet*decay;
    echoCursor=(echoCursor+1)%5053;
    let voice=(clean+wet*decay*0.52)*(settings[23] as f64)*0.237;
    if absf(voice)>0.027{duck+=0.012*(0.37-duck);}else{duck+=0.000093*(1.0-duck);}
    return voice;
}
// Fixed captures timestamp the start of a block. Real-time mixing covers
// the elapsed interval ending at the current camera time.
fn voiceBlock(frames:i64,tracks:const i16[:]){
    var clear:i64=0;while clear<frames{narration[clear]=0.0;clear+=1;}
    if speechCue>=17 && settings[23]>0{
        let count=(offsets[..][speechCue+1]-offsets[..][speechCue])/2;
        voiceBlockStart=voiceFrame;
        if voiceFrame*22050<count*48000{
            loadCue(speechCue);decodeVoice(cuePCM[..count],speechCue,0,frames,voiceFrame);
            voiceFrame+=frames;
        }
        return;
    }
    if loadedCue<0 || film==0 || settings[23]==0{return;}
    var target=dialogueFrame(filmTime);
    if !filmFixed{target-=frames;if target<0{target=0;}}
    let drift=target-voiceFrame;
    if drift>2496 || drift< -2496{voiceFrame=target;resetVoiceDelay();}
    voiceBlockStart=voiceFrame;
    var out:i64=0;
    while out<frames{
        let at=voiceBlockStart+out;
        let line=lineAt(film,(at as f64)/48000.0);
        if line!=voiceLine{voiceLine=line;if line>=0{spoken+=1;}}
        if line<0{break;}
        let end=dialogueFrame(cueEnd(line));
        var stop=end-voiceBlockStart;if stop>frames{stop=frames;}
        if stop<=out{finish(146);}
        let relative=at-dialogueFrame(cueStart(line));
        let count=(offsets[..][line+1]-offsets[..][line])/2;
        if tracks.len==0{
            loadCue(line);decodeVoice(cuePCM[..count],line,out,stop,relative);
        }else{
            let start=(offsets[..][line]-offsets[..][0])/2;
            decodeVoice(tracks[start..start+count],line,out,stop,relative);
        }
        out=stop;
    }
    voiceFrame=voiceBlockStart+frames;
}
fn decodeVoice(decoded:const i16[:],line:i64,first:i64,stop:i64,relative:i64){
    let fear=film==3 || (film==1 && line>=3);
    let stride=22050.0*lineSpeed(line)/48000.0;
    var i=first;
    while i<stop{
        let p=((relative+i-first) as f64)*stride;
        let base=p as i64;if base+1>=decoded.len{break;}
        let alpha=p-(base as f64);
        let raw=((decoded[base] as f64)*(1.0-alpha)+(decoded[base+1] as f64)*alpha)/32768.0;
        var tremor:f64=1.0;
        if fear{
            let t=((voiceBlockStart+i) as f64)/48000.0;
            tremor=1.0+0.07*sin(33.0*t+1.6*sin(t*4.32));
        }
        narration[i]=raw*tremor;i+=1;
    }
}
