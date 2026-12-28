fn checkNarration(){
    openBank();spoken=0;settings[8]=9;settings[9]=0;settings[10]=0;settings[23]=8;
    var kind:i64=1;
    while kind<=3{
        beginFilm(kind);
        let before=spoken;var step:i64=0;
        while step<((filmLength*60.0) as i64){
            filmTime=((step+1) as f64)/60.0;
            renderSound(800);step+=1;
        }
        let count=spoken-before;
        if kind==1 && count!=9{finish(146);}
        if kind!=1 && count!=3{finish(147);}
        kind+=1;
    }
    if spoken!=15{finish(148);}
    puts(cs("PASS 15 voice cues on the three subtitle timelines\0"));
    beginFilm(1);filmTime=0.04;renderSound(2048);
    filmTime=0.08;renderSound(2048);
    if energy(0)<=0.0{finish(149);}
    settings[23]=0;renderSound(2048);
    if energy(0)!=0.0{finish(150);}
    settings[23]=8;finishFilm();renderSound(2048);
    if energy(0)!=0.0{finish(151);}
    puts(cs("PASS isolated dialogue volume and immediate skip silence\0"));
    checkThreadDialogue();
    checkCueBoundaries();
    checkNarrationSeek();
}
// Compare the serial cue cache against the full, worker-local PCM array.
fn checkThreadDialogue(){
    startWorker();if !hasWorker{return;}
    var sampleBlock:f64[800];var id:i64=0;
    while id<15{
        film=1;if id>=9{film=2;}if id>=12{film=3;}
        filmTime=cueStart(id)+0.4;silenceVoice();voiceBlock(800,cuePCM[..0]);
        if voiceLine!=id{finish(176);}
        var j:i64=0;while j<800{sampleBlock[j]=narration[..][j];j+=1;}
        silenceVoice();submitMix(800);completeMix();
        if voiceLine!=id{finish(177);}
        j=0;while j<800{if sampleBlock[..][j]!=narration[..][j]{finish(178);}j+=1;}
        id+=1;
    }
    stopWorker();film=0;silenceVoice();
    puts(cs("PASS all 15 dialogue blocks match the serial and threaded storage paths\0"));
}
// A 128 ms block starts 12 ms before a cue. Compare the clean stream
// with two blocks split exactly where the subtitle changes.
fn checkCueBoundaries(){
    var joined:f64[6144];var id:i64=0;var differences:i64=0;var transitions:i64=0;
    startWorker();var workerChecks:i64=0;
    while id<15{
        film=1;if id>=9{film=2;}if id>=12{film=3;}
        let start=cueStart(id);
        let count=(offsets[..][id+1]-offsets[..][id])/2;
        let duration=(count as f64)/(22050.0*lineSpeed(id));
        if lineAt(film,start)!=id || lineAt(film,start+duration-0.00001)!=id{finish(156);}
        if start>0.0{
            transitions+=1;
            silenceVoice();filmTime=start+0.116;voiceBlock(6144,cuePCM[..0]);
            var i:i64=0;while i<6144{joined[i]=narration[..][i];i+=1;}
            silenceVoice();filmTime=start;voiceBlock(576,cuePCM[..0]);
            i=0;while i<576{
                if absf(joined[..][i]-narration[..][i])>0.00000001{differences+=1;}i+=1;
            }
            filmTime=start+0.116;voiceBlock(5568,cuePCM[..0]);
            var energy:f64=0.0;i=0;while i<5568{
                let sample=narration[..][i];energy+=sample*sample;
                if absf(joined[..][576+i]-sample)>0.00000001{differences+=1;}i+=1;
            }
            if energy<=0.0{finish(157);}
            if hasWorker{
                silenceVoice();submitMix(6144);completeMix();
                if voiceLine!=id{finish(159);}
                i=0;while i<6144{
                    if joined[..][i]!=narration[..][i]{finish(160);}i+=1;
                }
                workerChecks+=1;
            }
        }
        id+=1;
    }
    logNum("Dialogue transitions tested %ld\n\0",transitions);
    logNum("Partition-dependent samples %ld\n\0",differences);
    if differences!=0 || transitions!=12{finish(158);}
    puts(cs("PASS all dialogue clips fit and 12 internal boundaries are sample accurate\0"));
    if hasWorker && workerChecks!=12{finish(161);}
    logNum("Worker boundary blocks matched %ld\n\0",workerChecks);
    stopWorker();film=0;silenceVoice();
}
fn checkNarrationSeek(){
    beginFilm(1);filmTime=0.1;renderSound(4800);
    // Jump over an entire cue and check alignment inside the next one.
    filmTime=8.6;voiceBlock(4800,cuePCM[..0]);
    if voiceLine!=2 || voiceFrame!=412800 || voiceBlockStart!=408000{finish(162);}
    if echoCursor!=0 || duck!=1.0{finish(163);}
    // Line 2 runs at unity speed. 320 output frames span 147 source samples.
    var j:i64=1;var signal:f64=0.0;while j<15{
        let wanted=(cuePCM[..][147*j] as f64)/32768.0;
        if absf(narration[..][320*j]-wanted)>0.00000001{finish(164);}
        signal+=absf(wanted);j+=1;
    }
    if signal<=0.0{finish(165);}
    pendingFrames=32;finishFilm();
    if pendingFrames!=0 || voiceFrame!=0 || echoCursor!=0 || voiceLine!= -1{finish(166);}
    puts(cs("PASS post-stall PCM alignment, echo reset and skip queue flush\0"));
}
