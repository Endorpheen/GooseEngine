fn testPacing(){
    timedFrames=1000;
    var i:i64=0;
    while i<1000{sampleWindow[i]=10000.0;i+=1;}
    sampleWindow[7]=50000.0;
    if slowRate(100)!=7142 || slowRate(1000)!=2000{finish(140);}
    puts(cs("PASS slowest 1 percent and 0.1 percent frame averages\0"));
    timedFrames=0;
}
