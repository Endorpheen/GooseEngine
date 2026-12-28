// One set of cues drives both subtitles and the audio timeline.
fn cueStart(i:i64)->f64{
    if i==1{return 4.2;}if i==2{return 8.5;}if i==3{return 12.5;}
    if i==4{return 17.0;}if i==5{return 21.4;}if i==6{return 25.5;}
    if i==7{return 30.0;}if i==8{return 34.3;}if i==10{return 4.0;}
    if i==11{return 8.3;}if i==13{return 4.1;}if i==14{return 8.4;}
    return 0.0;
}
fn lineAt(kind:i64,t:f64)->i64{
    var first:i64=0;var last:i64=8;
    if kind==1{if t>=39.4{return -1;}}
    else if kind==2{first=9;last=11;if t>=11.9{return -1;}}
    else if kind==3{first=12;last=14;if t>=13.0{return -1;}}
    else{return -1;}
    while last>first && cueStart(last)>t{last-=1;}return last;
}
fn lineText(i:i64)->const u8[:]{
    if i==0{return "03.17 AM   /   MY APARTMENT. I THINK.";}
    if i==1{return "I WAS ADDICTED. I CALLED IT A HOBBY.";}
    if i==2{return "TONIGHT I TOOK TOO MUCH LSD.";}
    if i==3{return "THE WALLS STARTED BREATHING. THEN THEY GREW BEAKS.";}
    if i==4{return "THE CRUCIBLE   /   CHECK IN IS PERMANENT.";}
    if i==5{return "DEMON PELICANS. OF COURSE.";}
    if i==6{return "THE CINDER WARDEN RULES THIS PLACE.";}
    if i==7{return "KILL THE FLOCK. KILL THE WARDEN. WAKE UP.";}
    if i==8{return "DIE HERE AND THE TRIP NEVER ENDS.";}
    if i==9{return "THE WARDEN BURNS. THE LOCK MELTS.";}
    if i==10{return "03.18 AM   /   HOME. ONE MINUTE LATER.";}
    if i==11{return "I PICK UP THE PHONE. THIS TIME I ASK FOR HELP.";}
    if i==12{return "THE EXIT WAS A PAINTING.";}
    if i==13{return "MY HALLUCINATION HAS A NEW PERMANENT RESIDENT.";}
    return "ME.   /   CHECKOUT NEVER.";
}
fn lineSpeed(i:i64)->f64{
    if i==1 || i==5{return 0.952;}
    if i==3 || i==7{return 1.035;}
    if i==8 || i==12 || i==14{return 0.914;}
    if i==11{return 1.0;}
    return 1.0;
}
fn cueEnd(line:i64)->f64{
    if line==8{return 39.4;}if line==11{return 11.9;}if line==14{return 13.0;}
    return cueStart(line+1);
}
fn dialogueFrame(t:f64)->i64{return (t*48000.0+0.5) as i64;}
