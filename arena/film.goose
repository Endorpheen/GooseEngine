// Timeline in wall-clock seconds. Every shot is built from the live renderer.
var film:i64=0;
var filmTime:f64=0.0;
var filmStart:f64=0.0;
var cueTime:f64=0.0;
var filmLength:f64=42.0;
var curtain:f64=0.0;
var nightmare:f64=0.0;
var filmPreview:bool=false;
var filmFixed:bool=false;var filmFrame:i64=0;
fn easeTime(a:f64,b:f64,t:f64)->f64{
    let f=clamp((t-a)/(b-a),0.0,1.0);return f*f*(3.0-2.0*f);
}
var stageArrival:bool=true;var arrivalReady:bool=false;
fn beginFilm(kind:i64){
    arrivalReady=false;
    sparkTime= -1.0;
    silenceVoice();
    releaseMouse();active=false;film=kind;filmFrame=0;page=8;filmTime=0.0;filmStart=now();cueTime= -0.01;
    filmLength=42.0;if kind!=1{filmLength=13.0;}
    logNum("Story sequence %ld\n\0",kind);
}
fn finishFilm(){
    silenceVoice();
    let kind=film;film=0;curtain=0.0;nightmare=0.0;sceneBend=0.0;
    logNum("Story elapsed ms %ld\n\0",(filmTime*1000.0) as i64);
    if kind==1{
        if arrivalReady{arrivalReady=false;activateRun();}else{startGame(false);}
    }
    else if kind==2{showPage(7);}else{showPage(6);}
}
fn outcome(victory:bool){
    active=false;
    if bench!=0{if victory{showPage(7);}else{showPage(6);}return;}
    if victory{beginFilm(2);}else{beginFilm(3);}
}
fn cue(at:f64,k:i64,level:f64){
    if cueTime<at && filmTime>=at{soundAt(k,eyeX,eyeY,eyeZ,level);}
}
fn filmCamera(){
    if !filmPreview{
        if filmFixed{filmTime=(filmFrame as f64)/60.0;filmFrame+=1;}else{filmTime=now()-filmStart;}
    }
    if filmTime>=filmLength{finishFilm();return;}
    let t=filmTime;
    rotC=1.0;rotS=0.0;armSpan=1.0;state=0;
    curtain=1.0-easeTime(0.0,1.2,t);nightmare=0.0;
    if film==1 && t<18.0 || film==2 && t>=4.0{
        var travel=easeTime(0.0,17.0,t);
        if film==1{
            nightmare=easeTime(5.1,16.3,t);
            curtain=maxf(curtain,easeTime(16.9,18.0,t));
        }else{
            travel=1.0-easeTime(4.0,12.5,t);
            curtain=maxf(1.0-easeTime(4.0,5.3,t),easeTime(11.9,13.0,t));
        }
        eyeX= -0.66+travel*0.94;eyeY=31.52+0.086*sin(t*0.65)+nightmare*0.17*sin(t*3.5);
        eyeZ= -2.94+travel*2.03;yaw=0.16-0.18*travel+0.098*nightmare*sin(t*2.1);
        pitch= -0.096+0.072*travel+0.08*nightmare*sin(t*1.7);
    }else if film==1{
        if t<26.0{
            let f=easeTime(18.0,26.0,t);eyeX= -4.4+5.0*f;eyeY=6.91-4.9*f;eyeZ= -21.2+10.51*f;
            yaw=0.31*(1.0-f);pitch= -0.25+0.19*f;nightmare=1.0-f;
            curtain=maxf(1.0-easeTime(18.0,18.65,t),easeTime(25.47,26.0,t));
        }else{
            let f=easeTime(26.0,40.5,t);eyeX= -0.53*(1.0-f);eyeY=1.09+0.63*f;eyeZ= -5.8-0.6*f;
            yaw=0.085*(1.0-f);pitch=0.162-0.112*f;
            curtain=maxf(1.0-easeTime(26.0,26.84,t),easeTime(39.1,40.45,t)*(1.0-easeTime(40.45,42.0,t)));
        }
    }else{
        eyeX=1.13*sin(0.42*t);eyeY=1.64;eyeZ= -5.9;yaw= -eyeX*0.16;pitch=0.12;
        if film==2{curtain=maxf(curtain,easeTime(3.21,4.0,t));}
        else {nightmare=easeTime(0.0,9.0,t);eyeY-=nightmare*0.86;curtain=maxf(curtain,easeTime(11.35,13.0,t));}
    }
    if arrivalShot(){
        if stageArrival && !arrivalReady && !bossOnly{prepareNewRun();arrivalReady=true;}
        arrivalView();
    }
    if film==1{
        cue(1.0,9,0.42);cue(5.8,22,0.89);cue(8.7,22,0.96);cue(11.5,15,0.71);
        cue(13.4,22,1.36);cue(15.1,15,1.23);cue(16.0,12,1.35);cue(17.46,2,1.8);
        cue(18.5,11,0.89);cue(21.3,15,1.26);cue(24.6,7,1.53);cue(27.1,8,2.1);
        cue(31.0,22,0.97);cue(34.15,21,1.3);cue(39.4,7,1.2);
    }else if film==2{
        cue(0.5,2,1.6);cue(2.4,13,1.2);cue(4.1,14,0.89);cue(9.0,9,0.34);
    }else{cue(0.5,8,2.0);cue(4.0,22,1.2);cue(7.5,15,0.97);cue(10.2,2,1.55);}
    cueTime=t;
}
fn storyWorld(){
    if arrivalShot(){
        countV=staticCount;setEmitter(49.0,3.54,-6.8,0.92);drawVisitors();drawPortals(filmTime);movingEnd=countV;mark(3);weapon(filmTime);return;
    }
    let t=filmTime;
    countV=staticCount;
    if eyeY>24.0{cityRoom(t);}
    else{
        setEmitter(0.0,3.56,2.4,1.26+nightmare);
        if film==1 && t<26.0{
            var j:i64=0;
            while j<3{
                let a=(j as f64)-1.0;
                flock[j]=Hunter{x:a*1.43,y:eyeY+0.39*sin(t*3.29+a),z:eyeZ+7.61-(t-18.0)*0.73,c:1.0,s:0.0,hp:3,wait:0.0,dive:0.0,cry:0.0,flash:0.0,tx:0.0,tz:0.0};
                pelican(j,t);j+=1;
            }
        }else if film!=1 || t<40.45{
            animate(t);rotC=1.0;rotS=0.0;
            if film==2{actors[0].y-=t*0.7;}
            silhouette=film==1 && t<30.0;originX=actors[0].x;originZ=actors[0].z;modelOn=true;bird(t);modelOn=false;silhouette=false;
            if film==3{
                var k:i64= -6;while k<=6{
                    let a=k as f64;let rise=easeTime(1.0+absf(a)*0.25,7.8,t);
                    iron();box(a*0.36,-2.98+rise*5.9,-4.21,0.073,6.0,0.124);
                    ember();box(a*0.36+0.034,-2.98+rise*5.9,-4.28,0.009,5.89,0.013);k+=1;
                }
            }
        }
        forgeWheel(0.0,3.7,11.0,1.36,t*0.19);
        if film!=1 || t<40.45{flame(-1.5,0.0,1.04,0.67,3.6,0.41);flame(1.5,0.0,1.04,0.67,3.6,-0.41);}
        if film==1 && t>=40.45{localY=0.0;weapon(t);}
    }
    movingEnd=countV;mark(3);
}
fn caption(line:const u8[:]){
    labelAt(800-9*line.len,802,line,3,0xffdbad);
}
fn subtitles(){
    overlayStart=countV;
    let t=filmTime;surfaceMode=10.0;
    let bar=(86.0*clamp((filmLength-t)*0.7,0.0,1.0)) as i64;
    rect(0,0,1600,bar,0x040608);rect(0,900-bar*118/86,1600,bar*118/86,0x040608);
    if bar>49{labelAt(1362,32,"ESC / SKIP",2,0xe29b69);}
    let line=lineAt(film,t);
    if line==8{
        rect(493,270,614,328,0x0b0b10);
        displayWord(601,304,"FRIED",0xffecdb,19);displayWord(589,399,"GOOSE",0xff5d24,9);
        labelAt(618,515,"A R E N A",3,0xffe6c6);labelAt(821,518,"THE CRUCIBLE",3,0xff7241);
    }
    if line>=0{caption(lineText(line));}
    surfaceMode=0.0;
}
