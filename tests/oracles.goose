fn approach(q:i64,k:i64){
    let p=oracleSpot(q,k);var i:i64=0;
    while i<16{
        yaw=(i as f64)*0.39269908;eyeX=p.x-1.6*sin(yaw);eyeZ=p.z-1.6*cos(yaw);
        feet=0.0;if eyeZ>60.0{feet=groundHeight(eyeX,eyeZ);}eyeY=feet+1.72;
        if !wall(eyeX,feet+0.02,eyeZ,0.28,1.66) && oracleFocus()==10*q+k{return;}
        i+=1;
    }
    logNum("Unreachable interaction %ld\n\0",10*q+k);finish(211);
}
fn earnAll(){
    var q:i64=0;while q<7{
        approach(q,0);keyAction(41);if speaker!=q{finish(212);}
        keyAction(9+answer(q));keyAction(9);
        approach(q,tokenFor(q));keyAction(41);
        if !owns(q+11){finish(213);}
        approach(q,0);keyAction(41);keyAction(10);keyAction(9);
        if !owns(q+1) || owns(q+11) || questEvent(q,1){finish(214);}
        q+=1;
    }
}
fn checkOracles(){
    openBank();oracleRules();bench=1;bossOnly=false;startGame(false);settings[23]=8;
    var q:i64=0;while q<7{
        logNum("Testing oracle %ld\n\0",q);
        clearProgress();approach(q,0);keyAction(41);keyAction(10+answer(q)%3);
        if questStages[..][q]!=4 || owns(q+1) || questEvent(q,answer(q)){finish(215);}
        keyAction(9);clearProgress();questEvent(q,answer(q));
        approach(q,9-tokenFor(q));keyAction(41);
        if questStages[..][q]!=4 || items!=0{finish(216);}
        clearProgress();questEvent(q,answer(q));questEvent(q,tokenFor(q));questEvent(q,2);
        if questStages[..][q]!=4 || items!=0{finish(217);}
        q+=1;
    }
    puts(cs("PASS seven refusals each for wrong answers, wrong seals and broken offerings\0"));
    clearProgress();questEvent(0,2);questEvent(0,5);questEvent(1,1);questEvent(2,1);
    questEvent(3,1);questEvent(3,4);questEvent(3,1);
    gamePath=cs("build/oracles.sav\0");bench=0;saveGame();active=false;
    clearProgress();checkpoint[114]=0.0;readCheckpoint();bench=1;startGame(true);
    if !canResume || !owns(11) || !owns(4) || questStages[1]!=1 || questStages[2]!=4 || !questEvent(0,1) || !owns(1){finish(218);}
    checkpoint[10]=249.0;let f=fopen(gamePath,cs("wb\0"));
    if f==0 || fwrite(unsafe_c_bits(unsafe_c_address<c_ptr<f64>>(checkpoint[0])) as i64,8,114,f)!=114{finish(219);}fclose(f);
    active=false;readCheckpoint();startGame(true);
    if !canResume || !exploring() || items!=0 || questStages[1]!=0{finish(220);}
    puts(cs("PASS checkpoint with seal, reward, refusal, active quest and legacy v249 migration\0"));
    startWorker();q=0;while q<7{
        var n:i64=0;while n<5{
            questStages[q]=n;sayNode(q);var j:i64=0;var peak:f64=0.0;
            while j<12{submitMix(2048);completeMix();readMouth(0.042);peak=maxf(peak,jawLevel);j+=1;}
            if peak<=0.01{finish(221);}endTalk();n+=1;
        }
        q+=1;
    }
    stopWorker();clearProgress();
    puts(cs("PASS all 35 voiced nodes drive jaw motion\0"));
}
