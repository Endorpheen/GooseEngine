fn testPacing(){
    timedFrames=1000;
    var i:i64=0;
    while i<1000{
        var us=10000.0;if i==7{us=50000.0;}
        retainInterval(i+1,us);i+=1;
    }
    if slowRate(100)!=7142 || slowRate(1000)!=2000{finish(140);}
    puts(cs("PASS slowest 1 percent and 0.1 percent frame averages\0"));
    timedFrames=16384;i=1;
    while i<=timedFrames{retainInterval(i,10000.0+((i*97)%16384) as f64);i+=1;}
    if slowIntervals[..][163]!=26220.0 || slowIntervals[..][0]!=26383.0{finish(141);}
    if slowRate(100)!=(100000000.0/26301.5) as i64 || slowRate(1000)!=(100000000.0/26375.0) as i64{finish(141);}
    puts(cs("PASS bounded exact tail retains the largest 164 out of 16384 shuffled intervals\0"));
    timedFrames=16385;noteFrame(20005.0);
    histogram[1000]=16368;histogram[2000]=17;
    if slowRate(1000)!=4998 || quantile(99)!=10005 || slowIntervals[..][163]!=26220.0{finish(142);}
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
    effectBase=12;
    while effectBase<=18{
        let slot=queryStorage+effectBase*8;
        wide(slot,3250);wide(slot+8,3350);wide(slot+16,3500);wide(slot+24,3700);
        wide(queryStorage+56,9000000+effectBase);
        let frame=(effectBase/6)*60;accumulateWindow(frame);accumulateWindow(frame+1);accumulateWindow(7680);
        if slowGpuIndex!=frame+1{finish(254);}
        var k:i64=0;var sum:f64=0.0;while k<5{
            let value=peakEffects[..][k];sum+=value;
            if effectWindows[..][frame/60*5+k]!=2.0*value{finish(254);}
            if k<4 && value!=((k+1)*100) as f64{finish(254);}
            k+=1;
        }
        if sum!=slowGpu[..][5] || sum!=1600.0{finish(254);}
        effectBase+=6;
    }
    testDeadlines();
    effectBase=0;puts(cs("PASS effects subpass timings partition the peak and windows with and without preparation stamps\0"));
    wide(queryStorage,0);wide(queryStorage+8,2800);i=0;
    while i<6{wide(queryStorage+96+8*i,50*(i+1)*(i+2));i+=1;}
    recordPrep(true);recordPrep(false);recordPrep(false);i=0;
    while i<7{
        let expected=(200*(i+1)) as f64;
        if prepStages[..][i]!=expected || prepStages[..][i+7]!=2.0*expected{finish(254);}
        i+=1;
    }
    puts(cs("PASS seven GPU preparation intervals with independent build and refit totals\0"));
    puts(cs("PASS GPU time partition, scale, frame deadline and window boundaries\0"));
}

fn testDeadlines(){
    clearDeadlines();effectBase=18;
    recordDeadline(gpuBudgetNs,false);recordDeadline(gpuBudgetNs+1.0,false);
    recordDeadline(gpuBudgetNs-1.0,true);recordDeadline(gpuBudgetNs+2.0,true);
    let v=deadlines[..];
    if v[0]!=1.0 || v[18]!=1.0 || v[36]!=1.0 || v[54]!=1.0 || v[20]!=1.0 || v[56]!=2.0{finish(254);}
    clearDeadlines();accumulateWindow(7680);
    var row:i64=18;if rayMode!=0 && refitAge==0{row=54;}
    var i:i64=3;var sum:f64=0.0;while i<=13{sum+=v[row+i];i+=1;}
    if sum!=v[row+1] || v[row+7]!=2000.0 || v[row+8]!=1000.0 || v[row+15]!=200.0{finish(254);}
    if v[row+14]+v[row+15]+v[row+16]+v[row+17]!=v[row+10]{finish(254);}
    clearDeadlines();i=0;while i<v.len{if v[i]!=0.0{finish(254);}i+=1;}
    puts(cs("PASS GPU deadline boundary, excess, build groups, stage sums, long runs and reset\0"));
}
