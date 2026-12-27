// Timeline in wall-clock seconds. Every shot is built from the live renderer.
var film:i64=0;
var filmTime:f64=0.0;
var filmStart:f64=0.0;
var cueTime:f64=0.0;
var filmLength:f64=42.0;
var curtain:f64=0.0;
var nightmare:f64=0.0;
var filmPreview:bool=false;
fn easeTime(a:f64,b:f64,t:f64)->f64{
    let f=clamp((t-a)/(b-a),0.0,1.0);return f*f*(3.0-2.0*f);
}
fn beginFilm(kind:i64){
    releaseMouse();active=false;film=kind;page=8;filmTime=0.0;filmStart=now();cueTime= -0.01;
    filmLength=42.0;if kind!=1{filmLength=13.0;}
    logNum("Story sequence %ld\n\0",kind);
}
fn finishFilm(){
    let kind=film;film=0;curtain=0.0;nightmare=0.0;sceneBend=0.0;
    logNum("Story elapsed ms %ld\n\0",(filmTime*1000.0) as i64);
    if kind==1{startGame(false);}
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
    if !filmPreview{filmTime=now()-filmStart;}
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
fn cityRoom(t:f64){
    let shift=nightmare;
    sceneBend=shift;sceneTime=t;
    material(0.78,0.69,0.55,0.13);box(0.0,29.89,0.0,10.0,0.22,10.0);
    material(0.72,0.76,0.81,0.11);box(0.0,33.85,0.0,10.0,0.15,10.0);
    box(-4.3,31.9,0.0,0.18,3.8,10.0);box(4.3,31.9,0.0,0.18,3.8,10.0);
    box(0.0,30.36,3.61,8.6,0.72,0.16);box(0.0,33.48,3.61,8.6,0.7,0.16);
    box(-3.23,31.87,3.61,2.14,2.5,0.16);box(3.23,31.87,3.61,2.14,2.5,0.16);
    if film==2{material(1.56,0.97,0.64,0.0);}else{material(0.24+shift*1.79,0.39,0.69,0.03);}
    box(0.0,33.0,15.0,34.0,24.0,0.35);
    var i:i64= -7;
    while i<8{
        let a=i as f64;let h=1.79+noise(a,6.0)*3.59;
        material(0.15,0.187,0.274,0.35);box(a*1.44,28.27+h*0.5,9.5+noise(a,2.0),1.42,h,1.0);
        var j:i64=0;while j<6{
            if noise(a,j as f64)>0.34 && (j as f64)*0.46<h-0.32{
                material(1.88,0.85,0.289,0.04);box(a*1.44,28.53+(j as f64)*0.46,8.98,0.24,0.16,0.03);
            }
            j+=1;
        }
        i+=1;
    }
    i= -3;while i<4{
        iron();box((i as f64)*0.713,31.93,3.5,0.064,2.51,0.096);i+=1;
    }
    iron();box(0.0,32.36,3.48,4.45,0.06,0.091);
    material(0.41,0.204,0.091,0.28);
    box(-0.2,30.79,1.25,3.76,0.14,1.54);
    box(-1.83,30.4,1.23,0.21,0.81,1.27);box(1.49,30.4,1.23,0.21,0.81,1.27);
    iron();box(-0.34,31.31,1.75,1.32,0.86,0.08);
    material(0.18+shift*1.88,0.57-shift*0.51,1.53-shift,0.01);
    box(-0.34,31.31,1.695,1.21,0.743,0.017);
    iron();box(-0.34,30.884,1.29,1.34,0.045,0.82);
    i=0;while i<11{
        let x= -0.81+0.091*(i as f64);steel();box(x,30.912,1.32,0.068,0.012,0.48);i+=1;
    }
    if film==2{stencil("03.18",-0.34,31.32,1.59,0.0,-1.0,0.024,2);}else{stencil("03.17",-0.34,31.32,1.59,0.0,-1.0,0.024,2);}
    material(0.94,0.92,0.79,0.1);box(0.92,30.886,1.08,0.68,0.031,0.87);
    material(0.89,0.84,0.68,0.12);oval(0.73,31.06,0.913,0.113,0.18,0.113,0.0,0.0,11);
    iron();box(-1.43,31.28,1.17,0.064,0.89,0.064);box(-1.43,30.899,1.17,0.42,0.064,0.4);
    material(1.4,0.73,0.16,0.17);oval(-1.43,31.82,1.17,0.431,0.28,0.43,0.0,0.51,19);
    gold();oval(-1.43,31.59,1.17,0.18,0.088,0.18,0.0,0.2,10);
    material(0.21,0.28,0.35,0.16);box(2.9,30.44,-0.5,2.1,0.87,3.44);
    material(0.79,0.766,0.682,0.13);box(2.89,30.915,0.1,2.08,0.22,2.15);
    oval(2.87,31.094,1.01,0.73,0.16,0.42,0.02,0.04,13);
    // Venetian blinds, radiator fins, a telephone and torn calendar slips.
    i=0;while i<9{
        let yy=33.03-(i as f64)*0.073;
        steel();box(0.0,yy,3.38,4.27,0.024,0.105);i+=1;
    }
    i=0;while i<15{
        material(0.56,0.51,0.48,0.26);box(-2.01+(i as f64)*0.138,30.36,3.36,0.114,0.63,0.181);i+=1;
    }
    iron();box(0.315,30.943,0.773,0.215,0.045,0.393);
    if film==2{material(0.13,0.93,1.63,0.0);}else{material(0.08,0.17,0.27,0.04);}
    box(0.315,30.97,0.769,0.184,0.012,0.321);
    i=0;while i<4{material(0.81,0.63,0.44,0.09);box(-0.96-(i as f64)*0.068,30.875+(i as f64)*0.006,0.8,0.38,0.005,0.27);i+=1;}
    material(0.46,0.23,0.126,0.22);box(-3.13,31.22,2.44,1.45,2.43,0.52);
    i=0;while i<4{let base=30.12+(i as f64)*0.572;iron();box(-3.13,base,2.06,1.41,0.076,0.33);
        var j:i64=0;while j<9{let n=noise(i as f64,j as f64);material(0.23+0.58*n,0.27,0.54-0.28*n,0.19);
            box(-3.72+(j as f64)*0.137,base+0.25,2.039,0.128,0.38+0.12*n,0.24);j+=1;}i+=1;
    }
    sceneBend=0.0;
    setEmitter(-1.12,31.61,0.89,1.6+0.8*shift*sin(t*5.0));
    if film==2{setEmitter(0.16,32.27,1.28,2.56);}
    if shift>0.38{
        i=0;while i<3{
            let a=(i as f64)-1.0;
            flock[i]=Hunter{x:a*1.26+sin(t)*0.14,y:31.65+0.18*cos(t*4.0+a),z:5.7-2.1*shift,c:1.0,s:0.0,hp:3,wait:0.0,dive:0.0,cry:0.0,flash:0.0,tx:0.0,tz:0.0};
            pelican(i,t);i+=1;
        }
        flame(-0.32,30.94,1.42,0.51,1.45*shift,0.19);
        flame(1.08,30.61,2.2,0.64,1.83*shift,0.32);
    }
}
fn storyWorld(){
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
    let t=filmTime;surfaceMode=10.0;
    let bar=(86.0*clamp((filmLength-t)*0.7,0.0,1.0)) as i64;
    rect(0,0,1600,bar,0x040608);rect(0,900-bar*118/86,1600,bar*118/86,0x040608);
    if bar>49{labelAt(1362,32,"ESC / SKIP",2,0xe29b69);}
    if film==1{
        if t<4.2{caption("03.17 AM   /   MY APARTMENT. I THINK.");}
        else if t<8.5{caption("I WAS ADDICTED. I CALLED IT A HOBBY.");}
        else if t<12.5{caption("TONIGHT I TOOK TOO MUCH LSD.");}
        else if t<17.0{caption("THE WALLS STARTED BREATHING. THEN THEY GREW BEAKS.");}
        else if t<21.4{caption("THE CRUCIBLE   /   CHECK IN IS PERMANENT.");}
        else if t<25.5{caption("DEMON PELICANS. OF COURSE.");}
        else if t<30.0{caption("THE CINDER WARDEN RULES THIS PLACE.");}
        else if t<34.3{caption("KILL THE FLOCK. KILL THE WARDEN. WAKE UP.");}
        else if t<39.4{
            rect(493,270,614,328,0x0b0b10);
            displayWord(601,304,"FRIED",0xffecdb,19);displayWord(589,399,"GOOSE",0xff5d24,9);
            labelAt(618,515,"A R E N A",3,0xffe6c6);labelAt(821,518,"THE CRUCIBLE",3,0xff7241);
            caption("DIE HERE AND THE TRIP NEVER ENDS.");
        }
    }else if film==2{
        if t<4.0{caption("THE WARDEN BURNS. THE LOCK MELTS.");}
        else if t<8.3{caption("03.18 AM   /   HOME. ONE MINUTE LATER.");}
        else if t<11.9{caption("I PICK UP THE PHONE. THIS TIME I ASK FOR HELP.");}
    }else{
        if t<4.1{caption("THE EXIT WAS A PAINTING.");}
        else if t<8.4{caption("MY HALLUCINATION HAS A NEW PERMANENT RESIDENT.");}
        else{caption("ME.   /   CHECKOUT NEVER.");}
    }
    surfaceMode=0.0;
}
