fn oracleLine(i:i64)->const u8[:]{
    if i==0{return "I WEAR YOUR FACE BUT DROWN AT A TOUCH. WHAT AM I";}
    if i==1{return "TOUCH THE MOON. THE SUN BOILS MY PATIENTS.";}
    if i==2{return "BRING ME THE MOON YOU STOLE.";}
    if i==3{return "YOUR SECOND HEART CAN BEAT BETWEEN WOUNDS.";}
    if i==4{return "THE POOL HAS REJECTED YOUR SKIN.";}
    if i==5{return "COMRADE. WHICH ORGAN EATS SUNLIGHT";}
    if i==6{return "SALUTE THE SUN. THE MOON IS ON STRIKE.";}
    if i==7{return "HAND OVER THE NATIONAL SUN.";}
    if i==8{return "MY SCALES WILL TAKE THE FIRST BITE.";}
    if i==9{return "YOUR PHOTOSYNTHESIS LICENSE IS REVOKED.";}
    if i==10{return "WHAT CLAPS BACK WITH NO HANDS IN AN EMPTY TENT";}
    if i==11{return "CATCH THE MOON BEFORE THE NEXT ACT.";}
    if i==12{return "MAY I HAVE MY SPOTLIGHT BACK";}
    if i==13{return "ENCORE. YOUR GUN WILL SING FASTER.";}
    if i==14{return "THE AUDIENCE DEMANDS YOUR SILENCE.";}
    if i==15{return "I KEEP YOUR TRACKS UNTIL I DRINK THE SUN. WHO AM I";}
    if i==16{return "STEAL THE SUN. LET THE HARES SLEEP.";}
    if i==17{return "GIVE ME THE DAY YOU HUNTED.";}
    if i==18{return "YOUR SHOTS NOW RUN WITH THE HARES.";}
    if i==19{return "THE HARES HAVE MEMORIZED YOUR SMELL.";}
    if i==20{return "WHAT DOES A FURNACE BREATHE TO STAY ALIVE";}
    if i==21{return "BRAND YOUR PALM ON THE SUN.";}
    if i==22{return "SHOW ME THE BURN ON YOUR HAND.";}
    if i==23{return "TAKE MY CROWN. THE WARDEN WILL FEEL IT.";}
    if i==24{return "THE FURNACE SPITS YOU OUT.";}
    if i==25{return "WHAT RISES FROM FIRE AND DIES IN THE WIND";}
    if i==26{return "SEAL THE MOON INSIDE MY CHIMNEY.";}
    if i==27{return "GIVE ME THE LID OF NIGHT.";}
    if i==28{return "MY BELLOWS WILL RELOAD YOUR GUN.";}
    if i==29{return "YOU ARE UNFIT TO BECOME SMOKE.";}
    if i==30{return "WHAT GROWS TEETH ON A PIPE WHEN WATER FREEZES";}
    if i==31{return "TOUCH THE SUN TO THAW THE LAST VALVE.";}
    if i==32{return "RETURN THE HEAT TO MY VEINS.";}
    if i==33{return "MY ICE WILL HOLD THE PAIN AT BAY.";}
    return "YOU MAY FREEZE ALONE.";
}
var speaker:i64= -1;
var speechCue:i64= -1;
var jawLevel:f64=0.0;
fn oracleName(q:i64)->const u8[:]{
    if q==0{return "NURSE BRINE";}if q==1{return "DELEGATE MOLT";}if q==2{return "MISTER HUSH";}
    if q==3{return "THE WHITE TRACKER";}if q==4{return "ABBOT CINDER";}if q==5{return "DEACON ASH";}
    return "SISTER RIME";
}
fn oraclePlace(q:i64)->const u8[:]{
    if q==0{return "BATHS";}if q==1{return "GLASS DOME";}if q==2{return "CIRCUS";}
    if q==3{return "FOREST";}if q==4{return "FOUNDRY";}if q==5{return "EXHAUST HALL";}
    return "COOLANT WORKS";
}
fn giftText(q:i64)->const u8[:]{
    if q==0{return "SECOND HEART / HEAL 2 AFTER SURVIVING A HEAVY HIT";}
    if q==1{return "IRON SCALES / 30 ARMOR AT ENTRY";}
    if q==2{return "ENCORE / 20 PERCENT SHORTER FIRE INTERVAL";}
    if q==3{return "HARE STEP / 30 PERCENT FASTER PROJECTILES";}
    if q==4{return "CINDER CROWN / 1 EXTRA DAMAGE TO THE WARDEN";}
    if q==5{return "BELLOWS / 50 PERCENT FASTER RELOAD";}
    return "ICE VEIL / LONGER PROTECTION AFTER A HIT";
}
fn replies(q:i64)->const u8[:]{
    if q==0{return "1 A TOWEL     2 A REFLECTION     3 MY DENTIST";}
    if q==1{return "1 A LEAF      2 A FIST           3 THE PARTY";}
    if q==2{return "1 A GHOST     2 A TICKET         3 AN ECHO";}
    if q==3{return "1 SNOW        2 A RECORD         3 A RABBIT";}
    if q==4{return "1 GOLD        2 OXYGEN           3 GUILT";}
    if q==5{return "1 A BISHOP    2 A SALARY         3 SMOKE";}
    return "1 A VALVE     2 ICICLES          3 A PLUMBER";
}
fn answer(q:i64)->i64{
    if q==1 || q==3{return 1;}if q==2 || q==5{return 3;}return 2;
}
fn tokenFor(q:i64)->i64{if q==0 || q==2 || q==5{return 5;}return 4;}
fn oracleRules(){
    branchCount=0;
    var q:i64=0;while q<7{
        var k:i64=1;while k<=3{
            var node:i64=4;if k==answer(q){node=1;}
            linkQuest(q,0,k,node,0,false,0);k+=1;
        }
        let target=tokenFor(q);
        linkQuest(q,1,target,2,0,false,11+q);
        linkQuest(q,1,9-target,4,0,false,0);
        linkQuest(q,2,1,3,11+q,true,q+1);
        linkQuest(q,2,2,4,11+q,true,0);
        q+=1;
    }
}
fn oracleSpot(q:i64,k:i64)->Joint{
    var x:f64=51.0;var z:f64= -5.3;
    if q==1{x=62.6;z=24.2;}if q==2{x=65.2;z= -24.4;}
    if q==3{x=64.0;z=65.0;}if q==4{x=26.0;z= -9.0;}
    if q==5{x=8.0;z=27.4;}if q==6{x=8.0;z= -27.4;}
    if k!=0{
        var side:f64=1.0;if k==5{side= -1.0;}
        if q==0 || q==4{z+=side*4.0;}
        else{
            x+=side*3.4;
            var depth:f64=1.4;if q>=5{depth=2.9;x-=side*1.35;}
            if q==2 || q==6{z-=depth;}else{z+=depth;}
        }
    }
    var y:f64=0.0;if z>60.0{y=groundHeight(x,z);}
    return joint(x,y,z);
}
fn oracleFocus()->i64{
    var best:f64=10.24;var id:i64= -1;
    var q:i64=0;while q<7{
        var k:i64=0;while k<=5{
            let p=oracleSpot(q,k);let dx=p.x-eyeX;let dz=p.z-eyeZ;let dy=p.y+1.48-eyeY;
            let d=dx*dx+dz*dz+dy*dy;
            if d<best && dx*dx+dz*dz>0.24 && absf(dy)<1.7 && (d<0.7 || dx*sin(yaw)+dz*cos(yaw)>0.42*sqrt(d)) && cast(eyeX,eyeY,eyeZ,dx,dy,dz,0.0)>=0.999{
                best=d;id=10*q+k;
            }
            if questStages[..][q]!=1{break;}if k==0{k=4;}else{k+=1;}
        }
        q+=1;
    }
    return id;
}
fn endTalk(){
    speaker= -1;speechCue= -1;jawLevel=0.0;trigger=false;pressed=false;silenceVoice();
}
fn sayNode(q:i64){
    endTalk();speaker=q;speechCue=17+5*q+questStages[..][q];loadCue(speechCue);
    let p=oracleSpot(q,0);let dx=p.x-eyeX;let dz=p.z-eyeZ;
    yaw=atan2(dx,dz);pitch=atan2(p.y+1.57-eyeY,maxf(0.2,sqrt(dx*dx+dz*dz)));
}
fn oracleKey(k:i64)->bool{
    if speaker>=0{
        if k==9 || k==36 || k==41{endTalk();}
        else if k>=10 && k<=12{
            let q=speaker;
            if questEvent(q,k-9){sayNode(q);saveGame();}
        }
        return true;
    }
    if k!=41 || !exploring(){return false;}
    let id=oracleFocus();if id<0{return false;}
    let q=id/10;
    if id%10==0{sayNode(q);}
    else if questEvent(q,id%10){
        soundAt(9,eyeX,eyeY,eyeZ,0.9);saveGame();
    }
    return true;
}
fn oracleHint(){
    let id=oracleFocus();
    if id<0{
        rect(1289,42,258,37,0x10151c);labelAt(1305,54,"TAB / RELICS",2,0xe2bf83);return;
    }
    let q=id/10;
    rect(490,659,620,64,0x10151c);
    labelAt(519,681,"F",3,0xfac673);
    if id%10==4{labelAt(574,681,"TOUCH THE SUN",3,0xffbb60);}
    else if id%10==5{labelAt(574,681,"TOUCH THE MOON",3,0x87f6fe);}
    else{labelAt(574,681,oracleName(q),3,0xf5ebd7);}
    labelAt(923,685,"TAB / RELICS",2,0xe2bf83);
}
fn oraclePanel(){
    if speaker>=0{
        let q=speaker;let n=questStages[..][q];
        rect(174,602,1252,243,0x0b111a);rect(174,602,6,243,0xefaf58);
        labelAt(218,630,oracleName(q),3,0xeeb15a);labelAt(1170,634,"ESC / LEAVE",2,0x94afa9);
        labelAt(218,685,oracleLine(q*5+n),3,0xfff0db);
        if n==0{labelAt(218,763,replies(q),3,0x81edda);}
        if n==1{labelAt(218,763,"F / LEAVE AND TOUCH ONE SEAL THEN RETURN",3,0x81edda);}
        if n==2{labelAt(218,763,"1 OFFER THE SEAL     2 SHATTER IT",3,0x81edda);}
        if n==3{labelAt(218,763,giftText(q),3,0x81edda);}
        if n==4{labelAt(218,763,"REFUSED / NO RELIC",3,0xfa856d);}
        return;
    }
    rect(170,89,1260,723,0x0b111a);labelAt(226,133,"RELICS OF THE CRUCIBLE",4,0xf0ba6c);
    labelAt(226,194,"F TO SPEAK OR TOUCH A SEAL / WRONG CHOICES ARE FINAL / ALL RELICS OPTIONAL",2,0xf1dfc4);
    var q:i64=0;while q<7{
        let y=255+q*76;let n=questStages[..][q];
        labelAt(226,y,oraclePlace(q),2,0xe3a960);labelAt(226,y+25,oracleName(q),2,0xf1dfc4);
        if n==0{labelAt(545,y+10,"UNANSWERED",2,0xa9bbc3);}
        if n==1{labelAt(545,y+10,oracleLine(q*5+1),2,0xf1dfc4);}
        if n==2{labelAt(545,y+10,"SEAL HELD / RETURN TO SPEAKER",2,0xf1dfc4);}
        if n==3{labelAt(545,y+10,giftText(q),2,0x81edda);}
        if n==4{labelAt(545,y+10,"REFUSED",2,0xfa856d);}
        q+=1;
    }
}
