fn input(){
    var dx:i64=0;var dy:i64=0;
    while XPending(display)>0{
        XNextEvent(display,addr(event));
        let kind=get(event);var code:i64=0;if kind>=2 && kind<=5{code=get(event+84);}
        if kind==33 && read64(event+56)==closeAtom {running=false;}
        if kind==2 || kind==3 {
            if code<256 {keys[code]=kind==2;}
            if kind==2 {
                if code==36 && (get(event+80)&8)!=0 {settings[1]=1-settings[1];saveSettings();rebuild=true;return;}
                keyAction(code);
            }
        }
        if (kind==4 || kind==6) && speaker<0 {
            if kind==6{inputEvents+=1;}
            if page==0 && kind==4 && code==4{wheel(-1);}if page==0 && kind==4 && code==5{wheel(1);}
            if captured && kind==6{dx=get(event+64)-displayW/2;dy=get(event+68)-displayH/2;}
            if page!=0{pointerX=get(event+64)*1600/displayW;pointerY=get(event+68)*900/displayH;}
            if page!=0 {menuPointer(kind==4 && code==1);}
            else if kind==4 && code==1 {if !captured{grab();}trigger=true;pressed=true;}
        }
        if kind==5 && code==1{trigger=false;}
        if kind==9 {focus=true;}
        if kind==10 && get(event+44)==0 {
            focus=false;releaseMouse();
            if page==0 && bench==0{showPage(2);}
        }
    }
    if captured && page==0 && speaker<0{
        if dx!=0 || dy!=0 {
            let gain=(settings[11] as f64)*0.0005;
            yaw+=(dx as f64)*gain;
            pitch=clamp(pitch-(dy as f64)*gain,-1.47,1.47);
            XWarpPointer(display,0,window,0,0,0,0,displayW/2,displayH/2);
            XFlush(display);
        }
    }
}
fn startGraphics(){
    beginGraphics();
    foundry();bakeNavigation();installLifts();detailPages();
    endGraphicsSetup(page==0);
}
fn updateEmitter(){
    if lightning>0.001{setEmitter(boltX,boltY+9.0,boltZ,lightning*1980.0);return;}
    if (exploring() || arrivalReady) && gateEmitter(){return;}
    if (active || arrivalReady) && !bossLive && waveNo<=3{
        var j:i64=0;while j<spawned{let h=flock[..][j];if h.hp>0{setEmitter(h.x+h.s*1.35,h.y+0.87,h.z-h.c*1.35,1.08);return;}j+=1;}
        setEmitter(0.0,2.4,0.0,0.26);return;
    }
    setEmitter(actors[0].x+1.65*rotS,actors[0].y+1.04,actors[0].z-1.65*rotC,0.89+0.08*sin(matchTime*7.0));
}
