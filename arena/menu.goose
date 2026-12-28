var page:i64=1;
var selection:i64=0;
var parentPage:i64=1;
var rebinding:bool=false;
var active:bool=false;
var health:i64=100;
var ammo:i64=36;
var bossHP:i64=60;
var reloadTime:f64=0.0;
var damage:f64=0.0;
var matchTime:f64=0.0;
var stepTimer:f64=0.0;
var configPath:i64=0;
var gamePath:i64=0;
var checkpoint:f64[147];
var canResume:bool=false;
var qualityChanged:bool=false;
fn saveSettings(){
    if bench!=0{return;}
    let f=fopen(configPath,cs("wb\0"));
    if f!=0 {fwrite(unsafe_c_bits(unsafe_c_address<c_ptr<i64>>(settings[0])) as i64,8,32,f);fclose(f);}
}
fn loadSettings(){
    configPath=getenv(cs("GOOSE_CONFIG\0"));gamePath=getenv(cs("GOOSE_SAVE\0"));
    if configPath==0{configPath=cs("arena.cfg\0");}
    if gamePath==0{gamePath=cs("arena.sav\0");}
    settings[1]=1;settings[2]=1;settings[3]=2;settings[4]=2;settings[5]=2;settings[6]=2;settings[7]=2;
    settings[8]=7;settings[9]=5;settings[10]=8;settings[11]=5;settings[12]=1;settings[13]=0;
    settings[23]=8;settings[24]=5;settings[25]=0;settings[26]=1;
    settings[16]=25;settings[17]=39;settings[18]=38;settings[19]=40;settings[20]=65;settings[21]=37;settings[22]=27;
    let f=fopen(configPath,cs("rb\0"));
    if f!=0 {
        var temp:i64[32];
        if fread(unsafe_c_bits(unsafe_c_address<c_ptr<i64>>(temp[0])) as i64,8,32,f)==32 {
            if temp[24]==5 && temp[23]>=0 && temp[23]<=10{settings[23]=temp[23];}
            if temp[27]==1{settings[25]=temp[25]&1;settings[26]=temp[26]&3;}
            var j:i64=0;
            while j<23{
                if temp[j]>=0 && temp[j]<=limitFor(j) && (j<16 || temp[j]>=8) && (j!=11 || temp[j]>0){settings[j]=temp[j];}
                j+=1;
            }
        }
        fclose(f);
    }
    settings[27]=1;
    readCheckpoint();
}
fn readCheckpoint(){
    canResume=false;
    let file=fopen(gamePath,cs("rb\0"));
    if file!=0{
        let n=fread(unsafe_c_bits(unsafe_c_address<c_ptr<f64>>(checkpoint[0])) as i64,8,147,file);
        canResume=(n==11 && checkpoint[10]==245.0) || (n==40 && checkpoint[10]==246.0) || (n==76 && checkpoint[10]==247.0) || (n==90 && checkpoint[10]==248.0) || (n==114 && checkpoint[10]==249.0) || (n==147 && checkpoint[10]==250.0);
        fclose(file);
    }
}
fn saveGame(){
    if bench!=0 || !active{return;}
    checkpoint[0]=eyeX;checkpoint[1]=feet;checkpoint[2]=eyeZ;checkpoint[3]=yaw;checkpoint[4]=pitch;
    checkpoint[5]=health as f64;checkpoint[6]=ammo as f64;checkpoint[7]=bossHP as f64;checkpoint[8]=matchTime;checkpoint[9]=hits as f64;checkpoint[10]=250.0;writeProgress(checkpoint[114..]);storeFlock();storeArsenal();
    checkpoint[76]=armor as f64;checkpoint[77]=armorBlocks as f64;
    var a:i64=0;while a<8{checkpoint[78+a]=armorTimer[a];if a<4{checkpoint[86+a]=liftClock[a];}a+=1;}
    checkpoint[11]=reserve as f64;checkpoint[12]=actors[0].x;checkpoint[13]=bossFloor;checkpoint[14]=actors[0].z;
    checkpoint[15]=rotC;checkpoint[16]=rotS;checkpoint[17]=attackCount as f64;checkpoint[18]=memory;checkpoint[19]=recovery;
    checkpoint[20]=lastX;checkpoint[21]=lastZ;checkpoint[22]=vy;checkpoint[23]=reloadTime;checkpoint[24]=damage;
    checkpoint[25]=lockedX;checkpoint[26]=lockedY;checkpoint[27]=lockedZ;
    var j:i64=0;while j<12{checkpoint[28+j]=pickupTimer[j];j+=1;}
    let f=fopen(gamePath,cs("wb\0"));
    if f!=0 {canResume=fwrite(unsafe_c_bits(unsafe_c_address<c_ptr<f64>>(checkpoint[0])) as i64,8,147,f)==147;fclose(f);}
}
fn prepareNewRun(){
    clearProgress();
    var i:i64=0;while i<64 {actors[i].life=0.0;i+=1;}
    resetBoss();clearFlock();resetUtilities();resetArsenal();resetVisitors();resetHydrology();herdReady=false;groundShock=0.0;
    hits=0;health=100;ammo=36;bossHP=60;matchTime=0.0;damage=0.0;reloadTime=0.0;
    vy=0.0;feet=0.0;eyeX=0.0;eyeY=1.72;eyeZ= -6.4;pitch=0.05;yaw=0.0;cooldown=0.0;
    if !bossOnly{waveNo=0;arrivalView();}
}
fn startGame(resume:bool){
    if !resume || !active{
        prepareNewRun();
        if resume && canResume{
            bossLive=true;
            eyeX=checkpoint[0];feet=checkpoint[1];eyeZ=checkpoint[2];yaw=checkpoint[3];pitch=checkpoint[4];eyeY=feet+1.72;
            health=checkpoint[5] as i64;ammo=checkpoint[6] as i64;bossHP=checkpoint[7] as i64;matchTime=checkpoint[8];hits=checkpoint[9] as i64;
            if checkpoint[10]>=246.0{
                reserve=checkpoint[11] as i64;actors[0].x=checkpoint[12];bossFloor=checkpoint[13];actors[0].z=checkpoint[14];actors[0].y=1.08+bossFloor;
                rotC=checkpoint[15];rotS=checkpoint[16];attackCount=checkpoint[17] as i64;memory=checkpoint[18];alert=memory>0.0;recovery=maxf(0.6,checkpoint[19]);
                lastX=checkpoint[20];lastZ=checkpoint[21];vy=checkpoint[22];reloadTime=checkpoint[23];damage=checkpoint[24];
                lockedX=checkpoint[25];lockedY=checkpoint[26];lockedZ=checkpoint[27];
                var j:i64=0;while j<12{pickupTimer[j]=checkpoint[28+j];j+=1;}
                if checkpoint[10]>=247.0{restoreFlock();}else{bossLive=true;}
                if checkpoint[10]>=250.0{readProgress(checkpoint[114..]);}
                if checkpoint[10]>=249.0{restoreArsenal();}
                if checkpoint[10]>=248.0{
                    armor=checkpoint[76] as i64;armorBlocks=checkpoint[77] as i64;
                    var a:i64=0;while a<8{armorTimer[a]=checkpoint[78+a];if a<4{liftClock[a]=checkpoint[86+a];}a+=1;}
                    a=0;while a<liftCount{solids[liftIDs[..][a]].y=liftHeight(a)-0.125;a+=1;}
                }
            }else if wall(eyeX,feet+0.29,eyeZ,0.28,1.55){eyeX=0.0;eyeZ= -6.4;feet=0.0;eyeY=1.72;}
        }
    }
    activateRun();
}
fn activateRun(){
    active=true;page=0;releaseMouse();grab();saveGame();
}
fn showPage(p:i64){
    if speaker>=0{endTalk();}
    if p==2 {saveGame();}
    if page==1 || page==2 {parentPage=page;}
    page=p;selection=0;rebinding=false;
    releaseMouse();
    logNum("Menu %ld\n\0",page);
}
fn limitFor(i:i64)->i64{
    if i==0 || i==13 || i==15{return 4;}if i==14{return 4;}
    if i==1 || i==2 || i==12{return 1;}
    if i>=3 && i<=7{return 3;}
    if i>=16{return 255;}
    return 10;
}
fn rows()->i64{
    if page==3{return 20;}
    if page==4{return 8;}
    if page==5{return 1;}
    if page==2{return 5;}
    if page>=6{return 2;}
    return 6;
}
fn rowHeight()->i64{if page==3{return 33;}return 61;}
fn rowY()->i64{if page==3{return 166;}if page==5{return 665;}if page==4{return 245;}return 367;}
fn backMenu(){
    if qualityChanged {rebuild=true;qualityChanged=false;}
    if page==2{startGame(true);}
    else if page==1 {if active{startGame(true);}else{selection=5;}}
    else {showPage(parentPage);}
}
fn changeOption(dir:i64){
    let i=selection;
    if i==16{settings[23]=(settings[23]+dir+11)%11;saveSettings();return;}
    if i==17{settings[25]=1-settings[25];saveSettings();return;}
    if i==18{settings[26]=(settings[26]+dir+4)%4;saveSettings();return;}
    if i==14 && (!supportedRT || getenv(cs("GOOSE_RT\0"))!=0){return;}
    let max=limitFor(i);
    settings[i]=(settings[i]+dir+max+1)%(max+1);
    if i==11 && settings[i]==0 {if dir>0{settings[i]=1;}else{settings[i]=10;}}
    if i==3 {var j:i64=4;while j<=7{settings[j]=settings[3];j+=1;}}
    if i<=7 || i==14 || i==15{qualityChanged=true;}
    logNum("Setting index %ld\n\0",i);logNum("Value %ld\n\0",settings[i]);
    saveSettings();
}
fn choose(){
    soundAt(9,eyeX,eyeY,eyeZ,0.65);
    if page==3{if selection==19{backMenu();}else{changeOption(1);}return;}
    if page==4{if selection==7{backMenu();}else{rebinding=true;}return;}
    if page==5{backMenu();return;}
    if page>=6{if selection==0{beginFilm(1);}else{showPage(1);}return;}
    if page==2{
        if selection==0{startGame(true);}
        else if selection==1{showPage(3);}
        else if selection==2{showPage(4);}
        else if selection==3{saveGame();active=false;showPage(1);}
        else{running=false;}
        return;
    }
    if selection==0{beginFilm(1);}
    else if selection==1{if canResume || active{startGame(true);}else{selection=0;}}
    else if selection==2{showPage(3);}
    else if selection==3{showPage(4);}
    else if selection==4{showPage(5);}
    else {running=false;}
}
fn keyAction(k:i64){
    if film!=0{if k==9 || k==36 || k==65{finishFilm();}return;}
    if rebinding {
        if k!=9 && k>=8 && k<256 && k!=36 {
            var j:i64=16;while j<=22{if settings[j]==k{settings[j]=settings[16+selection];}j+=1;}
            settings[16+selection]=k;saveSettings();
        }
        rebinding=false;return;
    }
    if page==0 {
        if oracleKey(k){return;}
        if k>=10 && k<=14{selectWeapon(k-10);}
        if k==9 {showPage(2);}
        if k==settings[22] && reserve>0 && ammo<capacity(equipped) && reloadTime<=0.0{reloadTime=0.84;soundAt(9,eyeX,eyeY,eyeZ,1.0);}
        return;
    }
    if k==9 {if page>=6{showPage(1);}else{backMenu();}return;}
    if k==36 || k==65 {choose();return;}
    if k==111 || k==116 || k==25 || k==39{
        var d:i64=1;if k==111 || k==25{d= -1;}
        selection=(selection+rows()+d)%rows();soundAt(9,eyeX,eyeY,eyeZ,0.32);
    }
    if page==3 && selection<19 && (k==113 || k==114){
        if k==113{changeOption(-1);}else{changeOption(1);}
        soundAt(9,eyeX,eyeY,eyeZ,0.37);
    }
}
fn menuPointer(click:bool){
    if film!=0{return;}
    if rebinding{return;}
    var edge:i64=532;if page==3 || page==4 {edge=727;}
    if pointerX>=74 && pointerX<edge && pointerY>=rowY() && pointerY<rowY()+rows()*rowHeight(){
        let next=(pointerY-rowY())/rowHeight();
        if selection!=next{soundAt(9,eyeX,eyeY,eyeZ,0.32);}
        selection=next;
        if click {if page==3 && pointerX<515 && selection<19{changeOption(-1);}else{choose();}}
    }
}
fn menuName(i:i64)->const u8[:]{
    if page==3{
        if i==0{return "RESOLUTION";}if i==1{return "FULLSCREEN";}if i==2{return "VSYNC";}if i==3{return "GRAPHICS";}
        if i==4{return "SHADOWS";}if i==5{return "REFLECTIONS";}if i==6{return "VOLUMETRICS";}if i==7{return "ANTI ALIASING";}
        if i==8{return "MASTER";}if i==9{return "MUSIC";}if i==10{return "EFFECTS";}if i==11{return "MOUSE SPEED";}
        if i==12{return "SHOW FPS";}if i==13{return "FPS LIMIT";}if i==14{return "RAY TRACING";}if i==15{return "EXPOSURE EV";}if i==16{return "DIALOGUE";}if i==17{return "INTENSE FLASHES";}if i==18{return "STAGE LIGHTS";}return "APPLY / BACK";
    }
    if page==4{
        if i==0{return "FORWARD";}if i==1{return "BACK";}if i==2{return "LEFT";}if i==3{return "RIGHT";}
        if i==4{return "JUMP";}if i==5{return "FIRE / LMB";}if i==6{return "RELOAD";}return "BACK TO MENU";
    }
    if page==5{return "BACK";}
    if page>=6{if i==0{return "NEW GAME";}return "MAIN MENU";}
    if page==2{if i==0{return "RESUME";}if i==1{return "SETTINGS";}if i==2{return "CONTROLS";}if i==3{return "MAIN MENU";}return "EXIT";}
    if i==0{return "NEW GAME";}if i==1{return "CONTINUE";}if i==2{return "SETTINGS";}if i==3{return "CONTROLS";}if i==4{return "CREDITS";}return "EXIT";
}
fn capValue()->i64{
    let n=settings[13];
    if n==1{return 30;}if n==2{return 60;}if n==3{return 120;}if n==4{return 144;}return 0;
}
fn optionName(i:i64)->const u8[:]{
    if i==17{if settings[25]==0{return "OFF";}return "ON";}
    if i==18{if settings[26]==0{return "32";}if settings[26]==1{return "64";}if settings[26]==2{return "128";}return "256";}
    let n=settings[i];
    if i==0{
        if n==1{return "1280 X 720";}if n==2{return "1920 X 1080";}if n==3{return "2560 X 1440";}if n==4{return "3840 X 2160";}return "AUTO";
    }
    if i==1 || i==2 || i==12{if n==0{return "OFF";}return "ON";}
    if i>=3 && i<=7{
        if n==0{return "LOW";}if n==1{return "MEDIUM";}if n==2{return "HIGH";}return "ULTRA";
    }
    if i==14{
        if !supportedRT{return "UNAVAILABLE";}
        if getenv(cs("GOOSE_RT\0"))!=0{return "ENV OVERRIDE";}
        if n==0{return "RASTER";}if n==1{return "RT SHADOWS";}if n==2{return "HYBRID";}if n==4{return "RT PROBES";}return "PATH X3";
    }
    if i==15{if n==1{return "-2";}if n==2{return "-1";}if n==3{return "+1";}if n==4{return "+2";}return "0";}
    if i==13 && n==0{return "UNLIMITED";}
    return "";
}
fn keyName(k:i64)->const u8[:]{
    if k==65{return "SPACE";}if k==37{return "CTRL";}if k==50{return "SHIFT";}
    if k==111{return "UP";}if k==116{return "DOWN";}if k==113{return "LEFT";}if k==114{return "RIGHT";}
    return "";
}
fn drawMenu(t:f64){
    var w:i64=542;if page==3 || page==4 {w=752;}
    rect(0,0,w,900,0x0d1118);rect(w,0,2,900,0x582e22);
    ribbon(78,115,91,110,52,60,0xff682c);ribbon(87,109,99,104,64,74,0xffae5f);labelAt(128,61,"GOOSE ENGINE    /    04",2,0xf29154);
    if page==1 {
        displayWord(72,119,"FRIED",0xffefe0,19);displayWord(62,211,"GOOSE",0xff713b,9);
        labelAt(76,318,"A R E N A",3,0xffdebc);rect(262,329,46,2,0xc3512b);labelAt(330,324,"THE CRUCIBLE",2,0xcdab98);
    }
    if page==2{labelAt(78,185,"PAUSED",10,0xffefe0);}
    if page==3{labelAt(78,98,"SETTINGS",6,0xffefe0);}
    if page==4{labelAt(78,128,"CONTROLS",7,0xffefe0);labelAt(78,207,"SELECT A KEY TO REBIND",2,0xaaadb6);}
    if page==5{
        labelAt(78,154,"CREDITS",8,0xffefe0);labelAt(78,307,"GOOSE ENGINE",4,0xff7639);
        labelAt(78,373,"FRIED GOOSE / SNOWWING",2,0xf0dfd2);labelAt(78,420,"VULKAN   /   LINUX",2,0xf0dfd2);
        labelAt(78,468,"AUDIO   /   GOOSE MIXER",2,0xf0dfd2);
    }
    if page==6{labelAt(78,179,"FALLEN",9,0xec6a42);}
    if page==7{labelAt(78,179,"VICTORY",9,0xffd69a);}
    var i:i64=0;
    while i<rows(){
        let y=rowY()+rowHeight()*i;
        var col:i64=0xb3b6bc;
        if page==1 && i==1 && !canResume{col=0x5b606b;labelAt(333,y+20,"NO SAVE",2,0x776b66);}
        if i==selection{
            ribbon(76,w-32,76,w-53,y,y+rowHeight()-5,0x40241f);rect(76,y,5,rowHeight()-5,0xff6327);
            col=0xffdbad;letter(92,y+rowHeight()/2-9,62,2,0xff8037);
        }
        var size:i64=3;if page==3{size=2;}
        labelAt(124,y+rowHeight()/2-size*4,menuName(i),size,col);
        if page==3 && i<19 {
            let name=optionName(i);let sy=y+13;
            if name.len>0{labelAt(492,sy,name,2,col);}
            else{var n=settings[i];if i==16{n=settings[23];}if i==13{n=capValue();}number(552,sy,n,2,col);}
            if i==selection{letter(452,sy,60,2,0xff682c);letter(666,sy,62,2,0xff682c);}
        }
        if page==4 && i<7{
            let k=settings[16+i];let name=keyName(k);
            if rebinding && selection==i {labelAt(480,y+21,"PRESS KEY",2,0xff963c);}
            else if name.len>0{labelAt(480,y+21,name,2,col);}
            else if k>=24 && k<=33{letter(480,y+21,keyLetter("QWERTYUIOP",k-24),3,col);}
            else if k>=38 && k<=46{letter(480,y+21,keyLetter("ASDFGHJKL",k-38),3,col);}
            else if k>=52 && k<=58{letter(480,y+21,keyLetter("ZXCVBNM",k-52),3,col);}
            else{number(532,y+21,k,2,col);}
        }
        i+=1;
    }
    rect(78,831,w-132,1,0x50342e);
    labelAt(78,854,"ENTER SELECT   /   ESC BACK",2,0xa9a5a3);
    rect(w-2,402+(sin(t)*320.0) as i64,4,50,0xff7429);
}
fn interface(t:f64){
    overlayStart=countV;
    if page==0 && inspectPass!=10 && (speaker>=0 || keys[23]){surfaceMode=10.0;oraclePanel();surfaceMode=0.0;return;}
    surfaceMode=10.0;
    if page!=0 {drawMenu(t);}
    else {
        rect(56,786,259,74,0x0d1118);rect(1285,786,259,74,0x0d1118);
        utilityHUD();
        labelAt(74,801,"HEALTH",2,0xf87e4c);number(276,799,health,5,0xfff1de);
        meter(74,841,219,health,100,0xff592c);
        labelAt(1302,801,"RES",2,0x67e6ec);number(1391,801,reserve,2,0xffe6c6);number(1500,799,ammo,5,0xfff1de);meter(1302,841,219,ammo,capacity(equipped),hueOf(equipped));
        gunHUD();
        if exploring(){journeyHUD();oracleHint();}else{
        rect(577,41,446,42,0x0d1118);
        if !bossLive{
            if waveNo<=3{labelAt(602,53,"WAVE",2,0xffd393);number(664,53,waveNo,2,0xffe6b1);labelAt(725,53,"PELICANS LEFT",2,0xf6d8d1);number(972,53,12-killed,2,0xff7624);meter(577,76,446,12-killed,12,0xe64b84);}
            else{labelAt(624,52,"THE WARDEN IS RISING",3,0xff7025);}
        }else{labelAt(688,51,"THE CINDER WARDEN",2,0xffc48d);
        meter(577,76,446,bossHP,60,0xe44927);number(978,51,phase,2,0xff712a);}
        }
        var col:i64=0xfff1cd;if actors[0].life>0.17 || smallHit>0.0{col=0xff4a20;}
        rect(784,449,9,2,col);rect(807,449,9,2,col);rect(799,434,2,9,col);rect(799,457,2,9,col);
        if actors[0].life>0.17 || smallHit>0.0 {labelAt(781,480,"HIT",2,col);}
        if reloadTime>0.0{labelAt(758,526,"RELOAD",2,0x6eedff);}
        if ammo==0 && reserve==0{labelAt(656,531,"FIND AMMO / GOLD CELLS",2,0xffcd6b);}
        if picked>0.0{if pickedKind>=4{labelAt(701,699,weaponName(lastWeapon),3,hueOf(lastWeapon));}else if pickedKind==3{labelAt(728,699,"ARMOR UP",3,0xd779ff);}else if pickedKind==1{labelAt(721,699,"HEALTH UP",3,0x63ffe4);}else{labelAt(730,699,"AMMO UP",3,0xffce44);}}
        if state==1{labelAt(672,136,"BEAM / STRAFE",3,0xff8437);}
        if state==3{labelAt(674,136,"SLAM / EVADE",3,0xff5726);}
        if damage>0.0{rect(0,0,1600,7,0xff370e);rect(0,893,1600,7,0xff370e);}
        if settings[12]==1 && fpsValue>0{
            rect(35,42,236,36,0x0d1118);number(88,53,fpsValue,2,0xffdfb8);labelAt(111,53,"FPS",2,0xffdfb8);
            number(182,53,frameTenths/10,2,0xffdfb8);letter(194,53,46,2,0xffdfb8);number(206,53,frameTenths%10,2,0xffdfb8);labelAt(228,53,"MS",2,0xffdfb8);
        }
    }
    surfaceMode=0.0;
}
fn keyLetter(name:const u8[:],idx:i64)->i64 {return name[idx] as i64;}
