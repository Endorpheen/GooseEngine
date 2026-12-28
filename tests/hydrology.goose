fn verifyHydrology(){
    if !coveredCell(0.026,0.031,0.15,0.056) || coveredCell(0.024,0.5,0.5,0.5) || coveredCell(0.5,0.0,0.5,0.5) || coveredCell(0.5,0.5,0.014,0.5) || coveredCell(0.5,0.5,0.5,0.023){finish(236);}
    puts(cs("PASS full water coverage requires all four cell corners above the bank transition\0"));
    openHydrology();resetHydrology();
    let a=64*128+65;let b=a+1;
    watershedHeight[a]=4.0;watershedHeight[b]=2.0;liquidMap[a]=0.28;
    let initial=storedWater();advanceWater(0.0,0.0,8.0);waitWater();
    if liquidMap[..][b]<=0.0 || absf(storedWater()-initial)>0.0001{finish(230);}
    puts(cs("PASS downhill neighbor transfer and closed water balance\0"));
    climateReady=false;prepareBasins();
    // This headless route emits no vertices. Borrow the idle fixed staging
    // array for both 128 by 128 maps and the 49 by 49 local field.
    let ticks=option("GOOSE_HYDRO_STEPS\0",120);
    if ticks<24 || ticks>14400{finish(231);}
    routeWeather(false,ticks);var i:i64=0;
    while i<16384{data[i]=liquidMap[..][i];data[16384+i]=frozenMap[..][i];i+=1;}
    i=0;while i<2401{data[32768+i]=waterMass[..][i];i+=1;}
    let present=storedWater();let transport=edgeTransport;
    let residual=absf(present-(totalInput-totalLoss));
    if residual>0.00005*maxf(1.0,totalInput) || transport<1.0 || present<=0.0{finish(232);}
    routeWeather(true,ticks);
    let completed=waterSteps;let began=now();restoreView(64.07,99.11);
    let returnCost=now()-began;let rebuilt=runoffViews;
    var delta:f64=0.0;var drift:f64=0.0;var first:f64=0.0;i=0;
    while i<16384{
        delta=maxf(delta,absf((data[..][i]-liquidMap[..][i]) as f64));
        delta=maxf(delta,absf((data[..][16384+i]-frozenMap[..][i]) as f64));i+=1;
    }
    i=0;while i<2401{first=maxf(first,absf((data[..][32768+i]-waterMass[..][i]) as f64));i+=1;}
    restoreView(64.0,99.0);i=0;
    while i<2401{drift=maxf(drift,absf((data[..][32768+i]-waterMass[..][i]) as f64));i+=1;}
    logNum("Hydrology steps per route %ld\n\0",ticks);
    logNum("Away simulation seconds %ld\n\0",(ticks-4)/4);
    logNum("Input litres %ld\n\0",(totalInput*1000.0) as i64);
    logNum("Removed litres %ld\n\0",(totalLoss*1000.0) as i64);
    logNum("Reference stored litres %ld\n\0",(present*1000.0) as i64);
    logNum("Returned stored litres %ld\n\0",(storedWater()*1000.0) as i64);
    logNum("Mass residual millilitres %ld\n\0",(residual*1000000.0) as i64);
    logNum("Regional max difference nm %ld\n\0",(delta*1000000000.0) as i64);
    logNum("First frame max difference nm %ld\n\0",(first*1000000000.0) as i64);
    logNum("Repeated frame max difference nm %ld\n\0",(drift*1000000000.0) as i64);
    logNum("Return CPU us %ld\n\0",(returnCost*1000000.0) as i64);
    if delta>0.000001 || first>0.000001 || drift>0.000001 || absf(present-storedWater())>0.001{finish(233);}
    if edgeTransport!=transport || waterSteps!=completed || runoffViews!=rebuilt{finish(234);}
    if absf(soundDelay(343.42,20.0)-1.0)>0.0001 || soundDelay(100.0,-10.0)<=soundDelay(100.0,20.0){finish(235);}
    puts(cs("PASS paired weather routes, return continuity, no replay and temperature-dependent thunder delay\0"));
    closeHydrology();resetHydrology();
    verifyWaterColumn();resetHydrology();
}
fn verifyWaterColumn(){
    catchX=24;catchZ= -24;watershed=true;wetCells=4;
    let a=cellAddress(48,0);let b=cellAddress(49,0);
    let c=cellAddress(48,1);let d=cellAddress(49,1);
    waterMass[a]=2.0;waterMass[b]=3.0;waterMass[c]=4.0;waterMass[d]=6.0;
    hydraulicBed[a]=0.0;hydraulicBed[b]=0.25;hydraulicBed[c]= -0.25;hydraulicBed[d]=0.5;
    let near=runoffColumn(64.0+1.0/3.0,60.0+1.0/3.0);
    let far=runoffColumn(65.0,61.0);
    if absf(near.depth-2.75)>0.00001 || absf(far.depth-4.75)>0.00001 || absf(far.level-5.0015)>0.00001{finish(237);}
    if absf(runoffDepth(64.0+2.0/3.0,60.0+2.0/3.0)-3.5)>0.00001{finish(238);}
    if runoffDepth(64.0,59.999)>0.0 || runoffDepth(64.0+196.0/3.0,60.0)>0.0{finish(239);}
    puts(cs("PASS water surface triangles, diagonal, wrapped columns and window bounds\0"));
    eyeX=64.0+1.0/3.0;eyeZ=60.0+1.0/3.0;eyeY=near.level-0.001;
    if !submerged(){finish(240);}
    runoffIce=1.0;if submerged(){finish(241);}runoffIce=0.0;
    eyeY=near.level+0.001;if submerged(){finish(242);}
    feet=0.0;eyeY=1.72;vy=0.0;pitch=0.0;
    var i:i64=0;while i<320{movePlayer(0.008,0.0,0.0,false);i+=1;}
    if submerged() || absf(near.level-feet-1.28)>0.01{finish(243);}
    puts(cs("PASS flood immersion, frozen exclusion and buoyant recovery\0"));
}
