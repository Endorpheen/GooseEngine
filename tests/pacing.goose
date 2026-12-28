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
    queryStorage=record(0);stampScale=2.0;
    wide(queryStorage+24,1000);wide(queryStorage+64,1500);wide(queryStorage+72,2500);
    wide(queryStorage+80,3000);wide(queryStorage+88,3200);wide(queryStorage+32,4000);wide(queryStorage+56,9000000);
    accumulateWindow(59);accumulateWindow(60);accumulateWindow(7680);
    let v=gpuWindows[..];
    if slowGpuIndex!=60 || slowGpu[..][3]!=1000.0 || slowGpu[..][5]!=1600.0{finish(254);}
    if v[0]!=18000000.0 || v[6]!=1.0 || v[7]!=v[0] || v[8]!=v[0] || v[15]!=v[0]{finish(254);}
    if v[1]!=1000.0 || v[2]!=2000.0 || v[3]!=1000.0 || v[4]!=400.0 || v[5]!=1600.0{finish(255);}
    puts(cs("PASS GPU time partition, scale, frame deadline and window boundaries\0"));
}
