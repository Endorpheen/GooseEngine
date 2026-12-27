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
