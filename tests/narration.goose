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
    free(bank);bank=0;
    puts(cs("PASS isolated dialogue volume and immediate skip silence\0"));
}
