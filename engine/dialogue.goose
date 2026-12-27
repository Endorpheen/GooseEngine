// PCM bank appended to the native ELF by the Goose builder. All voice data
// is resident before the first frame. No file I/O runs on the mix thread.
extern fn fseek(file:i64,offset:i64,origin:i32)->i32;
extern fn snd_pcm_drop(handle:i64)->i32;
extern fn snd_pcm_prepare(handle:i64)->i32;
var bank:i64=0;
var offsets:i64[17];
var windowPCM:i16[8192];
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
    if fseek(f,-136,2)!=0 || fread(unsafe_c_bits(unsafe_c_address<c_ptr<i64>>(offsets[0])) as i64,8,17,f)!=17 || offsets[16]!=0x475343564f494345{finish(142);}
    let length=offsets[15]-offsets[0];
    if length<=0 || length>16000000{finish(143);}
    var i:i64=0;while i<15{if offsets[i]>=offsets[i+1]{finish(144);}i+=1;}
    bank=calloc(length+16,1);
    if bank==0 || fseek(f,offsets[0],0)!=0 || fread(bank,1,length,f)!=length{finish(145);}
    fclose(f);
}
fn silenceVoice(){
    mixStart=now();voiceCursor=0.0;voiceLine= -1;duck=1.0;echoCursor=0;
    memset(unsafe_c_bits(unsafe_c_address<c_ptr<f64>>(echoes[0])) as i64,0,40424);
    if pcm!=0{snd_pcm_drop(pcm);snd_pcm_prepare(pcm);pendingFrames=0;}
}
fn voiceBlock(frames:i64){
    memset(unsafe_c_bits(unsafe_c_address<c_ptr<f64>>(narration[0])) as i64,0,frames*8);
    if bank==0 || film==0 || settings[23]==0{return;}
    // Align block intervals to the camera clock. Keep phase continuous for
    // normal jitter and resynchronize after stalls instead of queuing lines.
    let seconds=(frames as f64)/48000.0;
    let drift=filmTime-(voiceCursor+seconds);
    if absf(drift)>0.052{voiceCursor=maxf(0.0,filmTime-seconds);}
    let line=lineAt(film,voiceCursor);
    if line!=voiceLine{voiceLine=line;if line>=0{spoken+=1;}}
    if line>=0{
        let start=offsets[..][line]-offsets[0];
        let count=(offsets[..][line+1]-offsets[..][line])/2;
        let rate=22050.0*lineSpeed(line);
        let location=maxf(0.0,voiceCursor-cueStart(line))*rate;
        let index=location as i64;
        if index+1<count{
            let available=count-index;
            var size=available;if size>8192{size=8192;}
            memcpy(unsafe_c_bits(unsafe_c_address<c_ptr<i16>>(windowPCM[0])) as i64,bank+start+2*index,size*2);
            let decoded=windowPCM[..];var p=location-(index as f64);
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
