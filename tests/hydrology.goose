// Both observers receive the same input sequence. Only the sampled region
// changes. Compare all cells, not a few selected pixels or just the sum.
fn routeWeather(away:bool,ticks:i64){
    resetHydrology();runoffIce=0.0;groundPack=0.0;snowDepth=0.0;
    var k:i64=0;while k<ticks{
        let phase=k%120;
        var rain:f64=0.0;var air:f64= -9.0;
        if phase<32{rain=0.004;air=9.0;}
        if phase>=76{air=6.0;rain=0.001;}
        advanceWater(rain,0.00028,air);
        if away && k>3{
            if k%4==0{restoreView(267.0,487.0);}
        }else{restoreView(64.0,99.0);}
        k+=1;
    }
    waitWater();
}
fn verifyHydrology(){
    openHydrology();resetHydrology();
    let a=64*128+65;let b=a+1;
    watershedHeight[a]=4.0;watershedHeight[b]=2.0;liquidMap[a]=0.28;
    let initial=storedWater();advanceWater(0.0,0.0,8.0);waitWater();
    if liquidMap[..][b]<=0.0 || absf(storedWater()-initial)>0.0001{finish(230);}
    puts(cs("PASS downhill neighbor transfer and closed water balance\0"));
    climateReady=false;prepareBasins();
    var water:f32[16384];var ice:f32[16384];var detail:f32[2401];
    let ticks=option("GOOSE_HYDRO_STEPS\0",120);
    if ticks<24 || ticks>14400{finish(231);}
    routeWeather(false,ticks);var i:i64=0;
    while i<16384{water[i]=liquidMap[..][i];ice[i]=frozenMap[..][i];i+=1;}
    i=0;while i<2401{detail[i]=waterMass[..][i];i+=1;}
    let present=storedWater();let transport=edgeTransport;
    let residual=absf(present-(totalInput-totalLoss));
    if residual>0.00005*maxf(1.0,totalInput) || transport<1.0 || present<=0.0{finish(232);}
    routeWeather(true,ticks);
    let completed=waterSteps;let began=now();restoreView(64.0,99.0);
    let returnCost=now()-began;let rebuilt=runoffViews;
    var delta:f64=0.0;var drift:f64=0.0;var first:f64=0.0;i=0;
    while i<16384{
        delta=maxf(delta,absf((water[..][i]-liquidMap[..][i]) as f64));
        delta=maxf(delta,absf((ice[..][i]-frozenMap[..][i]) as f64));i+=1;
    }
    i=0;while i<2401{first=maxf(first,absf((detail[..][i]-waterMass[..][i]) as f64));i+=1;}
    restoreView(64.0,99.0);i=0;
    while i<2401{drift=maxf(drift,absf((detail[..][i]-waterMass[..][i]) as f64));i+=1;}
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
}
