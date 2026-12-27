fn testPacing(){
    timedFrames=1000;
    var i:i64=0;
    while i<1000{sampleWindow[i]=10000.0;i+=1;}
    sampleWindow[7]=50000.0;
    if slowRate(100)!=7142 || slowRate(1000)!=2000{finish(140);}
    puts(cs("PASS slowest 1 percent and 0.1 percent frame averages\0"));
    timedFrames=16384;noteFrame(10005.0);
    if sampleWindow[..][16383]!=10005.0{finish(141);}
    timedFrames=16385;noteFrame(20005.0);
    histogram[1000]=16368;histogram[2000]=17;
    if slowRate(1000)!=4998 || quantile(99)!=10005 || sampleWindow[..][16383]!=10005.0{finish(142);}
    histogram[1000]=0;histogram[2000]=0;
    puts(cs("PASS long profile crosses the exact sample window and uses histogram lows\0"));
    timedFrames=0;
}
