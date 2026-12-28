fn main(){
    solid(0.0,-0.5,0.0,40.0,1.0,40.0);
    solid(0.0,2.0,2.0,4.0,4.0,1.0);
    solid(3.0,0.12,0.0,1.0,0.24,2.0);
    eyeZ=0.0;
    var i:i64=0;
    while i<100{movePlayer(0.008,1.0,0.0,false);i+=1;}
    if eyeZ>1.221 || eyeZ<1.17 {finish(21);}
    puts(cs("PASS wall\0"));
    eyeZ=0.0;i=0;
    while i<64 {movePlayer(0.008,0.0,1.0,false);i+=1;}
    if absf(feet-0.24)>0.001 {finish(22);}
    puts(cs("PASS step\0"));
    movePlayer(0.008,0.0,0.0,true);
    i=0;
    while i<45 {movePlayer(0.008,0.0,0.0,false);i+=1;}
    if feet<1.49 {finish(23);}
    while i<120 {movePlayer(0.008,0.0,0.0,false);i+=1;}
    if !grounded || absf(feet-0.24)>0.001 {finish(24);}
    puts(cs("PASS jump and landing\0"));
    eyeX=0.0;eyeZ=0.0;eyeY=1.72;
    actors[0].y=1.72;actors[0].z=4.0;
    shoot();i=0;
    while i<40 {updateActors(0.008,false);i+=1;}
    if hits!=0 || actors[1].life>0.0 {finish(25);}
    puts(cs("PASS projectile blocked by wall\0"));
    checkMixer();
    total=0;foundry();
    eyeX=0.0;eyeZ= -7.83;feet=0.0;vy=0.0;yaw=0.0;
    i=0;while i<573{movePlayer(0.008,0.0,1.0,false);i+=1;}
    logNum("Gallery X mm %ld\n\0",(eyeX*1000.0) as i64);
    if eyeX<25.0 || absf(feet-3.6)>0.001{finish(51);}
    puts(cs("PASS bridge, east doorway, 15 steps, gallery\0"));
    eyeX=0.0;eyeZ= -7.83;feet=0.0;vy=0.0;
    i=0;while i<301{movePlayer(0.008,-1.0,0.0,false);i+=1;}
    if eyeZ> -21.0 || feet>0.01{finish(52);}
    puts(cs("PASS lower hall beneath upper deck\0"));
    eyeX=0.0;eyeZ=7.83;feet=0.0;vy=0.0;
    i=0;while i<573{movePlayer(0.008,0.0,-1.0,false);i+=1;}
    if eyeX> -25.0 || absf(feet-3.6)>0.001{finish(53);}
    puts(cs("PASS west stairs and opposite bridge\0"));
    eyeX=8.0;eyeZ=19.5;feet=3.6;vy=0.0;
    i=0;while i<320{movePlayer(0.008,1.0,0.0,false);i+=1;}
    if eyeZ<33.0 || absf(feet-6.0)>0.01{finish(54);}
    puts(cs("PASS exhaust cathedral ascent to six metres\0"));
    eyeX= -8.0;eyeZ= -19.0;feet=0.0;vy=0.0;
    i=0;while i<362{movePlayer(0.008,-1.0,0.0,false);i+=1;}
    if eyeZ> -34.9 || feet>0.01{finish(55);}
    puts(cs("PASS lower coolant works bypass\0"));
    logNum("Collider count %ld\n\0",total);
    testBathRoute();
    testModulePacking();
    testRig();
    testCranium();
    testPoseCorners();
    testEyePatch();
    testEyeMaterials();
    testShadowSegment();
    testVolumeHull();
    testCanopy();
    testShow();
    testSkinHierarchy();
    testRefit();
    testSkinRows();
    testPoseBounds();
    testEncounter();
    fightSequence();
    testFlock();
    testUtilities();
    testArsenal();
    testStory();
    testJourney();
    testPortals();
    testWoodland();
    testLeafGrowth();
    checkVanes();
    testRibbonTips();
    testBill();
    checkStem();
    checkLoft();
    checkDocks();
    checkCoat();
    testThaw();
    checkOracles();
    testCampaign();
    testPacing();
    checkNarration();
    verifyHydrology();
    finish(0);
}
fn testBathRoute(){
    bakeNavigation();findRoute(88.0,10.0);
    if route[..][cell(0.0,0.0)]<0{finish(166);}
    var s:f64= -1.0;while s<=1.0{
        eyeX=26.0;eyeZ=10.0*s;feet=0.0;vy=0.0;yaw=0.0;pitch=0.0;
        var j:i64=0;while j<583{movePlayer(0.008,0.0,1.0,false);j+=1;}
        if eyeX<51.9{logNum("Transit stop mm %ld\n\0",(eyeX*1000.0) as i64);finish(167);}
        j=0;while j<583{movePlayer(0.008,0.0,-1.0,false);j+=1;}
        if eyeX>26.1{finish(168);}
        s+=2.0;
    }
    puts(cs("PASS both bath entrances and continuous navigation to the eclipse gallery\0"));
    eyeX=52.0;eyeZ=4.0;feet=0.0;vy=0.0;yaw=1.570796327;pitch= -0.98;
    var i:i64=0;while i<355{movePlayer(0.008,1.0,0.0,false);i+=1;}
    if !submerged() || feet< -3.61{finish(169);}
    i=0;while i<220{movePlayer(0.008,0.0,0.0,false);i+=1;}
    if submerged() || feet> -0.6{finish(170);}
    i=0;while i<450{movePlayer(0.008,-1.0,0.0,true);i+=1;}
    if eyeX>=54.0{logNum("Pool exit mm %ld\n\0",(eyeX*1000.0) as i64);logNum("Feet mm %ld\n\0",(feet*1000.0) as i64);finish(171);}
    yaw=0.0;pitch=0.0;vy=0.0;
    disturb(62.0,3.0,0.22);let crest=poolHeight(62.0,3.0,0.0);
    waterTick(2.72,eyeX,eyeZ,feet);
    if absf(crest-poolHeight(62.0,3.0,0.0)-0.22)>0.0001{finish(172);}
    puts(cs("PASS local wave impulse and decay\0"));
    puts(cs("PASS dive, flotation and powered exit onto the pool deck\0"));
}
fn testRig(){
    testRigidStream();
    let root=joint(0.0,1.0,0.0);let pole=joint(0.0,0.0,-1.0);
    var i:i64=0;while i<3{
        let foot=joint(0.0,1.0-(i as f64)*0.87,0.0);
        let leg=solveLimb(root,foot,pole,0.49,0.52);
        if absf(jlength(vectorTo(leg.root,leg.hinge))-0.49)>0.00001 || absf(jlength(vectorTo(leg.hinge,leg.tip))-0.52)>0.00001{finish(173);}
        if i==1 && (leg.hinge.z>=0.0 || jlength(vectorTo(leg.tip,foot))>0.00001){finish(174);}
        i+=1;
    }
    puts(cs("PASS limb lengths, reachable target, collapsed and extended IK poses\0"));
}
fn testSkinHierarchy(){
    worldRoot(4.0,2.0,3.0,0.0,1.0);
    bendJoint(1,0,joint(1.0,0.0,0.0),0.0,0.0,1.570796327);
    bendJoint(2,1,joint(2.0,0.0,0.0),0.51,0.0,0.0);
    if jlength(vectorTo(transformed(transforms[..][2],joint(2.0,0.0,0.0)),joint(4.0,3.0,4.0)))>0.00001{finish(182);}
    bindPair(1,5,2);weightVertex(0,0.0,0.67875,0.0,0.0);
    if bindWeights[..][0]!=7.0 || bindWeights[..][1]!=10.0 || absf((bindWeights[..][2] as f64)-0.5)>0.00001{finish(183);}
    puts(cs("PASS parent transforms, joint pivot and blended neck indices\0"));
}
fn testCanopy(){
    eyeX=64.0;eyeZ=14.0;feet=0.0;vy=0.0;yaw=0.0;pitch=0.0;
    var i:i64=0;while i<600{movePlayer(0.008,1.0,0.0,false);i+=1;}
    if eyeZ<40.5{finish(185);}
    i=0;while i<600{movePlayer(0.008,-1.0,0.0,false);i+=1;}
    if eyeZ>14.1{finish(186);}
    puts(cs("PASS pool to canopy and back through the same collision world\0"));
    i=0;while i<200{fabricTick((i as f64)*0.016);i+=1;}
    var energy:f64=0.0;i=0;while i<1540{
        let d=clothZ[..][i];if i%11==0 && d!=0.0{finish(187);}
        if !(absf(d)<2.0){finish(188);}energy+=d*d;i+=1;
    }
    if energy<0.01 || clothZ[..][10]==clothZ[..][76]{finish(189);}
    puts(cs("PASS fabric pin constraints, bounded displacement and independent edges\0"));
}
fn testShow(){
    var i:i64=0;while i<60{
        rainSamples(64.0,0.209,-41.0,(i as f64)/60.0,1.0/60.0,false);advanceFilm(1.0/60.0,0.13);i+=1;
    }
    if fluidContacts<260 || fluidContacts>480{finish(191);}
    var before:f64=0.0;i=0;while i<2401{before+=fluidDepth[..][i] as f64;i+=1;}
    advanceFilm(0.02,0.0);
    var after:f64=0.0;i=0;while i<2401{after+=fluidDepth[..][i] as f64;i+=1;}
    if before<1.0 || absf(after-before)>0.0001{finish(192);}
    puts(cs("PASS rainfall and conservative film exchange without drainage\0"));
    eyeX=64.0;eyeZ= -14.0;yaw=3.141592654;feet=0.0;vy=0.0;pitch=0.0;
    i=0;while i<608{movePlayer(0.008,1.0,0.0,false);i+=1;}
    if eyeZ> -40.0 || feet<0.2{finish(193);}
    var count:i64=32;
    while count<=256{
        stageLimit=count;prepareShow(0.47);var enabled:i64=0;i=0;
        while i<258{if projectValue(i,3)>0.0{enabled+=1;}i+=1;}
        if enabled!=count || lightCount!=count{finish(194);}
        testProjectorGrid(count);
        count*=2;
    }
    puts(cs("PASS projector grid support at height transitions and atlas borders\0"));
    stageLimit=0;lightCount=0;
    puts(cs("PASS continuous walk to ring and 32, 64, 128 and 256 active projectors\0"));
    let oldSelection=selection;let oldBench=bench;bench=1;selection=17;settings[25]=0;
    changeOption(1);if settings[25]!=1{finish(205);}changeOption(-1);if settings[25]!=0{finish(206);}
    selection=18;settings[26]=3;changeOption(1);if settings[26]!=0{finish(207);}
    selection=oldSelection;bench=oldBench;puts(cs("PASS flash opt-in, opt-out and stage light count control\0"));
}
fn testPortals(){
    doorSounds=false;active=false;var i:i64=0;
    while i<6{
        installPortals();let g=doors[..][i];
        let x=g.x-g.s*5.0;let z=g.z+g.c*5.0;
        if !portalWallHit(g.x,0.29,g.z,0.28,1.55){finish(211);}
        if castDoors(x,1.44,z,g.s*10.0,0.0,-g.c*10.0,0.01,1.0)>=1.0{finish(212);}
        eyeX=x;eyeZ=z;feet=0.0;var j:i64=0;
        while j<40{driveDoors(0.008);j+=1;}
        if doors[..][i].travel<=0.0 || doors[..][i].travel>=1.0{finish(213);}
        while j<260{driveDoors(0.008);j+=1;}
        if portalWallHit(g.x,0.29,g.z,0.28,1.55){finish(214);}
        eyeX=g.x;eyeZ=g.z;
        while j<585{driveDoors(0.008);j+=1;}
        if portalWallHit(g.x,0.29,g.z,0.28,1.55){finish(215);}
        eyeX=g.x+g.s*9.0;eyeZ=g.z-g.c*9.0;
        while j<1170{driveDoors(0.008);j+=1;}
        if doors[..][i].travel>0.01 || !portalWallHit(g.x,0.29,g.z,0.28,1.55){finish(216);}
        i+=1;
    }
    installPortals();doorSounds=true;
    puts(cs("PASS six portal drives, swept clearance, projectile occlusion, hold and return\0"));
}
fn testWoodland(){
    let origin=joint(-1.0,-3.0,0.0);let east=joint(0.0,-2.0,0.0);let south=joint(-1.0,0.0,1.0);let end=joint(0.0,4.0,1.0);
    if absf(planeSample(origin,east,south,-0.75,0.25)+2.0)>0.000001 || absf(planeSample(south,east,end,-0.25,0.75)-1.5)>0.000001{finish(191);}
    puts(cs("PASS independent terrain planes on both sides of the mesh diagonal\0"));
    eyeX=64.0;eyeZ=53.83;feet=0.0;vy=0.0;eyeY=1.72;pitch=0.0;yaw=0.0;doorSounds=false;
    var j:i64=0;while j<410{movePlayer(0.008,1.0,0.0,false);j+=1;}
    if eyeZ<71.5 || absf(groundHeight(eyeX,eyeZ)-feet)>0.073{finish(219);}
    j=0;while j<410{movePlayer(0.008,-1.0,0.0,false);j+=1;}
    if eyeZ>54.28 || absf(feet)>0.03{finish(220);}
    puts(cs("PASS walk through the north portal onto terrain and back\0"));
    eyeZ=91.0;herdSize=32;herdReady=false;forcedStorm=true;seasonOverride=90000;updateWeather(0.0);
    if snowDepth<0.99 || storm!=1.0{finish(221);}
    let y=groundHeight(63.0,81.0);pressGround(63.0,81.0,1.0);
    if y-groundHeight(63.0,81.0)<0.2{finish(222);}
    packTracks(64.0,76.0);let imprint=transforms[..][1];
    if imprint.u.y!=63.0 || imprint.v.y!=81.0 || imprint.w.y<0.39{finish(224);}
    let earlySnow=groundPack;let earlyCoat=coatPack;let earlyBranch=branchPack;updateWeather(0.1);
    if groundPack<=earlySnow || coatPack<=earlyCoat || branchPack<=earlyBranch{finish(225);}
    puts(cs("PASS height-field stamp packing and three independent deposition rates\0"));
    measureHerdMotion();
    if landingCount<18{finish(223);}
    logNum("Winter herd landings %ld\n\0",landingCount);
    puts(cs("PASS snow compaction and 32 independent jump trajectories\0"));
    herdSize=8;herdReady=false;forcedStorm=false;seasonOverride= -1;doorSounds=true;
}
fn testThaw(){
    let cold=SurfaceWater{snow:0.91,water:0.0,ice:0.0};
    climate=thermalStep(cold,9.0,8.0);groundPack=climate.snow;
    let waterGrip=gripAt(64.0,99.0);
    if climate.water<0.90 || coverAt(64.0,99.0)<0.99{finish(226);}
    climate=thermalStep(climate,-11.0,7.0);
    let skate=gripAt(64.0,99.0);
    if climate.ice<0.90 || skate>=waterGrip || waterGrip>=gripAt(72.0,99.0){finish(227);}
    eyeX=64.0;eyeZ=99.0;feet=groundHeight(eyeX,eyeZ);vy=0.0;driftX=2.0;driftZ=0.0;
    movePlayer(0.008,0.0,0.0,false);
    if eyeX<64.015{finish(228);}
    climate=thermalStep(climate,11.0,17.0);
    if absf(climate.water+climate.snow+climate.ice-0.91)>0.000001 || climate.ice>0.00001{finish(229);}
    puts(cs("PASS thaw, retained meltwater, freezing, sliding and water-equivalent conservation\0"));
}
fn testRefit(){
    testSceneCopies();
    let priorJoined=joinedBuilds;joinedBuilds=true;
    scratchNeeds[1]=8193;scratchNeeds[3]=4096;
    if scratchOffset(0)!=0 || scratchOffset(1)!=0 || scratchOffset(2)!=0{finish(244);}
    if scratchOffset(3)!=12288 || scratchOffset(4)!=16384{finish(244);}
    scratchNeeds[3]=4097;if scratchOffset(4)!=20480{finish(244);}
    joinedBuilds=false;if scratchOffset(3)!=0 || scratchOffset(4)!=0{finish(244);}
    joinedBuilds=priorJoined;
    puts(cs("PASS independent BLAS scratch ranges, alignment, shared top and serial fallback\0"));
    let pixels=3840*2160;
    if !preferTraversal(3,pixels,4,-1) || preferTraversal(3,pixels-1,4,-1){finish(244);}
    if preferTraversal(2,pixels,4,-1) || preferTraversal(3,pixels,1,-1){finish(244);}
    if preferTraversal(3,pixels,4,0) || !preferTraversal(1,1280*720,1,1){finish(244);}
    if structureFlags(1,true,4)!=5 || structureFlags(1,false,4)!=9{finish(244);}
    if structureFlags(1,true,1)!=4 || structureFlags(1,false,1)!=8{finish(244);}
    if structureFlags(3,true,4)!=4 || structureFlags(3,false,4)!=8{finish(244);}
    if structureFlags(0,false,4)!=4 || structureFlags(2,false,4)!=4 || structureFlags(4,false,4)!=4{finish(244);}
    puts(cs("PASS dynamic BLAS hint policy, update bit, overrides and unchanged static flags\0"));
    var sample:f32[12];sample[0]=0.0;sample[2]=0.0;sample[10]=0.1;sample[11]=0.0;
    if transmittingMesh(sample[..],1){finish(244);}
    sample[11]= -3.07;if !transmittingMesh(sample[..],1){finish(244);}
    sample[11]= -1.0;sample[10]= -0.96;sample[0]= -12.0;
    if !transmittingMesh(sample[..],1){finish(244);}
    paneFirst= -1;paneEnd=0;includePane(312,6);includePane(306,3);
    if !solidRange(300,306) || solidRange(306,318) || !solidRange(318,420){finish(244);}
    paneFirst= -1;paneEnd=0;
    puts(cs("PASS shadow opacity bounds, packed tags, overlapping groups and adjacent suffixes\0"));
    testSlotReuse();
    testHitLayout();
    refitPeriod=4;previousJobs=0;jobCount=1;poseBreak=false;
    skinJobs[0]=SkinJob{first:15,count:30,output:300,palette:0};
    if refitAllowed(10,300){finish(244);}
    skinJobs[0].output=900;
    if !refitAllowed(10,900) || !refitAllowed(10,900) || !refitAllowed(10,900){finish(245);}
    if refitAllowed(10,900) || refitAllowed(11,900){finish(246);}
    skinJobs[0].first=21;
    if refitAllowed(11,900){finish(247);}
    worldRoot(0.0,0.0,0.0,1.0,0.0);skinBounds[0]=joint(0.0,0.0,0.0);
    previousAxis[0]=joint(1.0,0.0,0.0);trackRoot(0,transforms[..][0]);
    if !refitAllowed(11,900){finish(248);}
    worldRoot(0.0,0.0,0.0,0.0,1.0);trackRoot(0,transforms[..][0]);
    if refitAllowed(11,900){finish(249);}
    jobCount=0;refitPeriod=0;previousJobs=0;poseBreak=false;
    refitPeriod=4;jobCount=2;volatileFirst=930;
    skinJobs[1]=SkinJob{first:87,count:12,output:942,palette:0};
    if refitBoundary(900,954)!=930 || refitAllowed(10,900){finish(244);}
    skinJobs[1].output=951;
    if refitBoundary(900,963)!=930 || !refitAllowed(10,900){finish(245);}
    let tooLarge=933+3*suffixLimit;
    if refitBoundary(900,tooLarge)!=tooLarge || refitAllowed((tooLarge-900)/3,900) || refitAllowed(10,900){finish(246);}
    volatileFirst= -1;jobCount=1;previousJobs=0;
    if rebuildInterval(1650000)!=4{finish(246);}
    automaticRefit=true;
    if rebuildInterval(1649999)!=4 || refitAllowed(1650000,900){finish(246);}
    var age:i64=1;while age<24{
        if !refitAllowed(1650000,900) || refitAge!=age{finish(246);}age+=1;
    }
    if refitAllowed(1650000,900) || !refitAllowed(1650000,900){finish(246);}
    poseBreak=true;
    if refitAllowed(1650000,900) || refitAge!=0{finish(246);}
    poseBreak=false;automaticRefit=false;jobCount=0;previousJobs=0;refitPeriod=0;
    puts(cs("PASS large BLAS cadence, explicit override and early pose invalidation\0"));
    puts(cs("PASS volatile particle range before later skin jobs and oversized fallback\0"));
    puts(cs("PASS BLAS slot movement, rebuild cadence, layout changes and pose discontinuity\0"));
}
fn testSlotReuse(){
    var surface:f32[36];var lane:i64=0;while lane<36{surface[lane]=0.0;lane+=1;}
    if !rigidSurface(surface[..],3){finish(244);}
    surface[34]= -0.28;if rigidSurface(surface[..],3){finish(244);}
    surface[34]= -0.431;if rigidSurface(surface[..],3){finish(244);}
    surface[34]=0.1;surface[35]=0.245;if rigidSurface(surface[..],3){finish(244);}
    surface[35]=0.81;if rigidSurface(surface[..],3){finish(244);}
    surface[35]= -2.50;if rigidSurface(surface[..],3){finish(244);}
    surface[35]=1.9;if rigidSurface(surface[..],3){finish(244);}
    puts(cs("PASS static material specialization rejects bark, wet film, soil and foliage\0"));
    materialCount=0;
    recordMaterialRun(1,true,true);recordMaterialRun(2,true,true);recordMaterialRun(3,false,false);recordMaterialRun(4,true,false);
    if materialCount!=3 || materialRuns[..][0]!=2 || materialRuns[..][1]!= -3 || materialRuns[..][2]!=4{finish(244);}
    recordMaterialRun(5,true,true);
    if materialCount!=4 || rigidRun[..][2] || !rigidRun[..][3] || materialRuns[..][3]!=5{finish(244);}
    var i:i64=6;while i<=132{recordMaterialRun(i,i%2==0,false);i+=1;}
    if materialCount!= -1{finish(244);}
    materialCount=0;
    puts(cs("PASS ordered material ranges, shared boundaries and overflow fallback\0"));
    var p:f32[4];p[0]=1.0;p[1]=0.0;p[2]=0.0;p[3]=0.0;
    savedCount[0]=0;savedCount[1]=0;
    beginReuse(0);if sameRig(0,13,300,0,p[..]){finish(244);}savedCount[0]=1;
    beginReuse(600);if sameRig(0,13,900,0,p[..]){finish(244);}savedCount[1]=1;
    beginReuse(0);if !sameRig(0,13,300,0,p[..]){finish(244);}
    beginReuse(0);if sameRig(0,13,300,0,p[..]){finish(244);}savedCount[0]=1;
    beginReuse(600);p[2]=0.00001;if sameRig(0,13,900,0,p[..]){finish(244);}
    beginReuse(0);p[2]=0.0;if sameRig(0,13,303,0,p[..]){finish(244);}savedCount[0]=1;
    beginReuse(0);if sameRig(0,12,303,0,p[..]){finish(244);}savedCount[0]=1;
    beginReuse(0);if sameRig(0,12,303,5,p[..]) || sameRig(reuseLimit,12,303,0,p[..]){finish(244);}
    let last=reuseLimit-1;
    beginReuse(0);if sameRig(last,32,1200,0,p[..]){finish(244);}savedCount[0]=reuseLimit;
    beginReuse(600);if sameRig(last,32,1800,0,p[..]){finish(244);}savedCount[1]=reuseLimit;
    beginReuse(0);if !sameRig(last,32,1200,0,p[..]){finish(244);}savedCount[0]=reuseLimit;
    beginReuse(600);p[3]= -1.1;if sameRig(last,32,1800,0,p[..]){finish(244);}
    beginReuse(0);if sameRig(last,32,1200,0,p[..]){finish(244);}
    savedCount[0]=0;savedCount[1]=0;
    puts(cs("PASS final pose cache entry, independent outputs and emission invalidation\0"));
    puts(cs("PASS pose slot isolation, missed submission, motion, offset, mesh and terrain rejection\0"));
}
fn testPoseBounds(){
    testTightPlanes();
    let saveX=eyeX;let saveY=eyeY;let saveZ=eyeZ;
    eyeX=0.0;eyeY=0.0;eyeZ=0.0;
    viewAxes[0]=joint(1.0,0.0,0.0);viewAxes[1]=joint(0.0,1.0,0.0);viewAxes[3]=joint(0.0,0.0,1.0);
    sunAxes[0]=viewAxes[..][0];sunAxes[1]=viewAxes[..][1];sunAxes[2]=viewAxes[..][3];
    let edge=PoseBox{center:joint(1.5,0.0,0.5),extent:joint(0.5,0.1,0.5)};
    let off=PoseBox{center:joint(1.6,0.0,0.5),extent:joint(0.5,0.1,0.5)};
    if outsideView(edge,true) || outsideView(edge,false) || !outsideView(off,true) || !outsideView(off,false){finish(250);}
    let behind=PoseBox{center:joint(0.0,0.0,-0.51),extent:edge.extent};
    if !outsideView(behind,true) || !outsideView(behind,false){finish(251);}
    var low:f64[3];var high:f64[3];casterGroups=0;
    low[0]=1.12;high[0]=2.0;low[1]= -0.5;high[1]=0.5;low[2]=0.23;high[2]=0.77;
    includeCasterPacket(3,low[..],high[..]);
    if !outsideView(casterBox(0),true){finish(252);}
    low[0]=1.0;includeCasterPacket(3+7*192,low[..],high[..]);
    if outsideView(casterBox(0),true){finish(252);}
    low[0]=3.0;high[0]=4.0;includeCasterPacket(3+casterGroup,low[..],high[..]);
    if casterGroups!=2 || !outsideView(casterBox(1),true) || outsideView(casterBox(0),true){finish(252);}
    includeCasterPacket(3+320*casterGroup,low[..],high[..]);
    if casterGroups!=2{finish(252);}casterGroups=0;
    puts(cs("PASS solar caster bounds, last packet overlap, separate groups and capacity limit\0"));
    beginBoxes(0);data[0]=1.0;data[1]=0.0;data[2]=0.0;
    includeBindPoint(0,0);includeBindPoint(1,0);finishBoxes(0);
    var i:i64=4;while i<28{rows[i]=0.0;i+=1;}
    rows[4]=1.0;rows[7]=3.0;rows[16]= -1.0;rows[19]= -3.0;
    natureKind=0;poseBox(0,2,0);
    if hiddenJob(0,true) || posedBoxes[..][3]<4.0{finish(252);}
    natureKind=5;poseBox(0,2,0);natureKind=0;
    if posedBoxes[..][3]>=0.0 || hiddenJob(0,true){finish(253);}
    testDisplacedBounds();
    eyeX=saveX;eyeY=saveY;eyeZ=saveZ;
    puts(cs("PASS pose bounds, opposing joint transforms, clip boundaries and displaced fallback\0"));
}
fn testLeafGrowth(){
    let prev=countV;countV=4094;
    bindPair(0,1,7);beginGrowth(1.0,0.0);
    weightVertex(0,1.0,3.0,0.0,0.0);weightVertex(4,1.8,3.2,0.3,1.0);
    endGrowth();weightVertex(8,1.8,3.2,0.3,1.0);
    let weights=bindWeights[..];
    if weights[2]!=weights[6] || weights[3]!=4095.0 || weights[7]!=4095.0 || weights[11]!=0.0 || weights[6]==weights[10]{finish(255);}
    if spraySide(0)!= -1.0 || spraySide(1)!=1.0{finish(255);}
    countV=prev;bindRigid(0);
    puts(cs("PASS leaf anchor, shared branch influence and independent wood weights\0"));
}
fn measureHerdMotion(){
    if absf(signedTurn(3.13,-3.13)-0.023185307)>0.000001{finish(234);}
    if settleCurve(0.0)!=0.0 || settleCurve(1.0)!=1.0 || settleCurve(0.5)!=0.5{finish(235);}
    initializeHerd();var previous:f64[48];var peak=0.0;var worst:i64=0;var who:i64=0;
    var apex=0.0;var flightSamples:i64=0;
    var airborne:bool[48];var starts:i64=0;var step:i64=0;
    while step<980{
        var i:i64=0;while i<herdSize{previous[i]=herd[..][i].angle;airborne[i]=herd[..][i].leap>0.0;i+=1;}
        herdStep(0.008);
        i=0;while i<herdSize{
            let a=herd[..][i];let delta=a.angle-previous[i];
            let angle=absf(atan2(sin(delta),cos(delta)));
            if angle>peak{peak=angle;worst=step;who=i;}
            if a.leap>0.0 && !airborne[i]{
                if starts==0{logNum("Launch phase us %ld\n\0",((a.wait-a.leap)*1000000.0) as i64);}
                if !(a.wait>=1.09 && a.wait<=1.31 && a.leap==a.wait){finish(236);}
                if !(absf(signedTurn(a.angle,atan2(a.dx,-a.dz)))<0.0001){finish(237);}
                let dx=a.goalX-a.x;let dz=a.goalZ-a.z;let reach=sqrt(dx*dx+dz*dz);
                if !(reach>=4.19999 && reach<=8.59001){logNum("Invalid jump range mm %ld\n\0",(reach*1000.0) as i64);finish(242);}
                let expected=groundHeight(a.goalX,a.goalZ);
                if !(absf(ballisticHeight(a.origin,a.vy,a.wait)-expected)<0.00001){finish(238);}
                starts+=1;
            }
            if a.leap>0.0{
                if !(absf(a.x+a.leap*a.dx-a.goalX)<0.00001 && absf(a.z+a.leap*a.dz-a.goalZ)<0.00001){finish(239);}
                let u=1.0-a.leap/a.wait;
                let end=ballisticHeight(a.origin,a.vy,a.wait);
                let lift=a.y-(a.origin+(end-a.origin)*u);
                if !(absf(lift-4.905*a.leap*(a.wait-a.leap))<0.00001){finish(240);}
                apex=maxf(apex,lift);flightSamples+=1;
            }
            i+=1;
        }
        step+=1;
    }
    logNum("Jump starts %ld\n\0",starts);
    logNum("Peak turn per 8 ms microradians %ld\n\0",(peak*1000000.0) as i64);
    logNum("Peak turn step %ld\n\0",worst);logNum("Peak turn animal %ld\n\0",who);
    logNum("Airborne samples %ld\n\0",flightSamples);
    logNum("Peak height above chord mm %ld\n\0",(apex*1000.0) as i64);
    if peak>0.04 || starts<18 || apex<1.45{finish(241);}
    puts(cs("PASS bounded prelaunch turns, aligned takeoff and ballistic flight\0"));
}
fn coatPos(i:i64)->Joint{
    let p=i*12;
    return joint(data[..][p] as f64,data[..][p+1] as f64,data[..][p+2] as f64);
}
fn rootPlaneError(root:Joint,vertices:i64)->f64{
    var i:i64=0;var furthest:f64= -1.0;
    while i<vertices{
        let a=coatPos(i);let b=coatPos(i+1);let c=coatPos(i+2);i+=3;
        let face=jcross(vectorTo(a,b),vectorTo(a,c));
        if jdot(face,face)<0.0000001{continue;}
        let axis=unitJoint(face);let plane=jdot(axis,a);
        let distance=jdot(axis,root)-plane;
        if plane<0.0{furthest=maxf(furthest,-distance);}else{furthest=maxf(furthest,distance);}
    }
    return absf(furthest);
}
fn checkVane(span:Joint,w:f64,curl:f64,len:i64){
    buffered=0;countV=0;
    quill(0.0,0.0,0.0,span.x,span.y,span.z,w,curl,0.53);
    if buffered!=len || countV!=len || surfaceMode!=0.0{finish(237);}
    var i:i64=0;while i<len{
        let a=coatPos(i);let b=coatPos(i+1);let c=coatPos(i+2);
        let area=jlength(jcross(vectorTo(a,b),vectorTo(a,c)));
        if !(area>0.000001){finish(237);}
        let k=i*12;
        if data[..][k+11]!=1.0 || data[..][k+9]<0.0 || data[..][k+9]>18.0{finish(237);}
        if i%12==0{
            if jlength(vectorTo(a,coatPos(i+6)))>0.000001 || data[..][k+4]!=data[..][k+76]{finish(237);}
            if i+12<len && jlength(vectorTo(c,coatPos(i+12)))>0.000001{finish(237);}
        }
        i+=3;
    }
    if jlength(vectorTo(span,coatPos(len-3)))>0.000001{finish(237);}
    // Keep an independent flat copy for geometry, material and UV comparisons.
    var original:f32[1728];i=0;
    while i<len*12{original[i]=data[..][i];i+=1;}
    smoothVanes=true;buffered=0;countV=0;
    quill(0.0,0.0,0.0,span.x,span.y,span.z,w,curl,0.53);
    smoothVanes=false;
    if countV!=len || buffered!=len{finish(237);}
    i=0;while i<len{
        let k=i*12;var j:i64=0;
        while j<12{
            if (j<3 || (j>=4 && j<=6) || j>=10) && original[k+j]!=data[..][k+j]{finish(237);}
            j+=1;
        }
        let code= -(data[..][k+3] as f64);
        let rail=floor(code*0.5);let v=code-2.0*rail;
        if absf(18.0*(rail-2.0)-(original[k+8] as f64))>0.00001 || absf(v*18.0-(original[k+9] as f64))>0.00001{finish(237);}
        let n=joint(data[..][k+8] as f64,data[..][k+9] as f64,data[..][k+7] as f64);
        if !(absf(jlength(n)-1.0)<0.00001){finish(237);}
        if i%12==0{
            j=7;while j<=9{
                if data[..][k+j]!=data[..][k+72+j]{finish(237);}
                if i+12<len && data[..][k+24+j]!=data[..][k+144+j]{finish(237);}
                j+=1;
            }
        }
        i+=1;
    }
}
fn checkVanes(){
    let oldCount=countV;let oldBuffer=buffered;let mode=surfaceMode;let scaleUV=density;
    density=18.0;surfaceMode=0.0;
    checkVane(joint(-2.51,0.61,0.36),0.168,-1.62,144);
    checkVane(joint(2.51,2.4,-0.3),0.168,-1.62,144);
    checkVane(joint(0.022,-0.21,-0.032),0.057,0.032,72);
    checkVane(joint(0.0,0.14,0.42),0.109,0.091,72);
    checkVane(joint(0.62,-0.18,0.0),0.111,0.45,72);
    buffered=oldBuffer;countV=oldCount;surfaceMode=mode;density=scaleUV;
    puts(cs("PASS feather triangle area, shared shaft, tip placement and vertex budgets\0"));
    puts(cs("PASS 504 ribbon vertices preserve positions, pigment and UV with shared unit normals\0"));
}
fn checkStem(){
    let prior=barkCoordinates;barkCoordinates=true;
    let saved=countV;let oldBuffer=buffered;buffered=0;
    var i:i64=0;while i<432{
        let a=6.283185307*((i%36) as f64)/36.0;
        let h=0.07+1.98*((i/72) as f64);let pine=(i/36)%2==1;
        stemVertex(h,a,pine);
        let tag=data[..][i*12+11] as f64;let grain=data[..][i*12+10] as f64;
        let angle=(tag-barkTagMin)/(barkTagMax-barkTagMin);
        if !cylindricalTag(tag) || absf(angle-a/6.283185307)>0.000001 || absf((grain-barkHeightBase)*384.0-h)>0.00001{finish(238);}
        let k=i*12;
        let n=joint(data[..][k+8] as f64,data[..][k+9] as f64,data[..][k+7] as f64);
        let p=coatPos(i);
        let axis=vectorTo(stemSurface(h-0.01,a,pine),stemSurface(h+0.01,a,pine));
        if absf(jlength(n)-1.0)>0.0001 || jdot(n,vectorTo(axisAt(h,pine),p))<=0.0 || absf(jdot(n,unitJoint(axis)))>0.008{finish(238);}
        if jlength(vectorTo(p,stemSurface(h,a+6.283185307,pine)))>0.00001{finish(238);}
        i+=1;
    }
    buffered=0;countV=0;
    stemVertex(-0.47,0.0,true);stemVertex(10.84,0.0,true);stemVertex(10.84,6.283185307,true);
    if data[..][11]!=barkTagMin || data[..][35]!=barkTagMax || data[..][22]!=data[..][34]{finish(238);}
    if !plainSurface(data[..],3,0,0.0) || !plainSurface(data[..],3,4096,barkTagMax){finish(238);}
    if plainSurface(data[..],3,4096,-1.0) || transmittingMesh(data[..],3){finish(238);}
    if jlength(vectorTo(coatPos(1),coatPos(2)))>0.00001{finish(238);}
    barkCoordinates=prior;
    puts(cs("PASS cylindrical bark coordinates, seam closure and cross-page surface classes\0"));
    countV=saved;buffered=oldBuffer;
    puts(cs("PASS closed stem rings with outward normals following taper and root flares\0"));
}
fn checkCoat(){
    var stream:f32[36];stream[10]=0.134;stream[22]=0.13;stream[34]= -0.746;
    stream[11]=0.0;stream[23]=0.0;stream[35]=0.0;
    if !plainSurface(stream[..],2,0,0.0) || plainSurface(stream[..],3,0,0.0){finish(235);}
    stream[34]= -0.97;if plainSurface(stream[..],3,0,0.0){finish(235);}
    stream[34]= -0.61;if plainSurface(stream[..],3,0,0.0){finish(235);}
    stream[34]=0.13;stream[35]=1.0;
    if plainSurface(stream[..],3,0,0.0){finish(235);}
    stream[11]=0.81;stream[23]=0.81;stream[35]=0.81;
    if !plainSurface(stream[..],3,0,0.0) || plainSurface(stream[..],2,4096,0.0){finish(235);}
    if !plainSurface(stream[..],2,4096,stream[11] as f64){finish(235);}
    stream[23]=2.0;if plainSurface(stream[..],3,0,0.0){finish(235);}
    stream[11]=1.0;stream[23]=1.0;stream[35]=1.0;
    if !vaneSurface(stream[..],3,0,0.0) || vaneSurface(stream[..],2,4096,0.0){finish(235);}
    if !vaneSurface(stream[..],2,4096,1.0){finish(235);}
    stream[35]=0.0;if vaneSurface(stream[..],3,0,0.0){finish(235);}
    stream[35]=1.0;stream[22]= -0.28;if vaneSurface(stream[..],3,0,0.0){finish(235);}
    stream[22]=0.0;stream[11]= -3.0;if vaneSurface(stream[..],1,0,0.0){finish(235);}
    puts(cs("PASS opaque vane tags, split triangle, mixed tag, bark and pane exclusions\0"));
    puts(cs("PASS leaf, feather, skin and cross-page material selection\0"));
    puts(cs("PASS material classification keeps mixed and encoded meshes on the full shader\0"));
    bindRamp(1,2,joint(0.0,2.0,0.0),joint(0.0,3.0,-1.0));
    weightVertex(0,0.0,2.0,0.0,0.0);weightVertex(4,0.0,2.5,-0.5,0.0);weightVertex(8,0.0,3.0,-1.0,0.0);
    if bindWeights[..][2]!=0.0 || bindWeights[..][6]!=0.5 || bindWeights[..][10]!=1.0{finish(235);}
    bindRigid(0);puts(cs("PASS spatial neck blend independent of surface UVs\0"));
    countV=0;buffered=0;
    coat(0.0,0.0,0.0,1.0,1.0,1.0,0.0,0.0,14,640,0.16);
    var first:i64=14*11*6;var i:i64=0;var inside:i64=0;var flat:i64=0;var invalid:i64=0;
    var gap:f64=0.0;
    while i<640{
        let p=coatPos(first);let q=coatPos(first+1);let width=vectorTo(p,q);
        let root=offsetJoint(p,width,0.5);
        gap=maxf(gap,rootPlaneError(root,14*11*6));
        var count:i64=3;if i%4==0{count=9;}
        let tip=coatPos(first+count-1);let dir=vectorTo(root,tip);
        if jdot(dir,root)<=0.0{inside+=1;}
        if jlength(jcross(dir,width))<0.00001{flat+=1;}
        if !(jlength(dir)>0.01 && jlength(dir)<0.2 && jlength(width)>0.001 && jlength(width)<0.1){invalid+=1;}
        first+=count;i+=1;
    }
    logNum("Inward tufts %ld\n\0",inside);logNum("Degenerate ribbons %ld\n\0",flat);
    logNum("Out of range %ld\n\0",invalid);logNum("Total vertices %ld\n\0",countV);
    logNum("Largest tuft root gap nm %ld\n\0",(gap*1000000000.0) as i64);
    if !(gap<0.00001){finish(236);}
    if inside!=0 || flat!=0 || invalid!=0 || first!=countV{finish(234);}
    puts(cs("PASS outward coat growth and finite tuft spans on a unit sphere\0"));
    countV=0;buffered=0;
}
fn testShadowSegment(){
    testLampWalls();
    testRigidPanes();
    beginPaneBounds(0);
    let lamp=joint(0.0,0.0,0.0);
    paneVertex(3,joint(-5.0,-2.0,3.0));
    if lampClearance(lamp)!=0.0{finish(228);}
    paneVertex(4,joint(5.0,-2.0,3.0));paneVertex(5,joint(0.0,2.0,3.0));
    if absf(lampClearance(lamp)-2.995)>0.000001{finish(228);}
    let previous=clipSkin;clipSkin=3;
    posedBoxes[0]=1.0;posedBoxes[1]=0.0;posedBoxes[2]=0.0;
    posedBoxes[3]=0.25;posedBoxes[4]=0.25;posedBoxes[5]=0.25;
    panePose(0);
    if absf(lampClearance(lamp)-0.745)>0.000001 || lampClearance(joint(1.0,0.0,0.0))!=0.0{finish(228);}
    beginPaneBounds(1);
    if absf(lampClearance(lamp)-2.995)>0.000001{finish(228);}
    posedBoxes[3]= -1.0;panePose(0);
    if lampClearance(lamp)!=0.0{finish(228);}
    beginPaneBounds(128);paneVertex(0,lamp);
    if lampClearance(lamp)!=0.0{finish(228);}
    beginPaneBounds(0);clipSkin=previous;
    puts(cs("PASS lamp clearance, partial triangles, moving panes, reset and overflow fallback\0"));
    // Near the far edge of the forest the projection along a wall normal
    // must not depend on translation parallel to that wall.
    let delta=contactBias(2.0);
    if delta<=0.0 || delta>0.00004 || contactBias(1088.0)>0.0011{finish(228);}
    puts(cs("PASS local shadow offset scale from close geometry to distant terrain\0"));
    // Compare the float32 reversed endpoints against the original segment
    // computed in double precision, including a distant world coordinate.
    var worst:f64=0.0;var i:i64=0;
    while i<512{
        let angle=(i as f64)*2.399963;
        let x=(sin(angle)*1088.0) as f32;
        let d=cos(angle*0.37) as f32;
        let far=(24.001+(i as f64)*2.6) as f32;let near=shadowNear as f32;
        let reverse=x+d*(far+near);
        let hitA=reverse-d*far;let hitB=reverse-d*near;
        let a=(x as f64)+(d as f64)*(near as f64);
        let b=(x as f64)+(d as f64)*(far as f64);
        worst=maxf(worst,maxf(absf((hitA as f64)-a),absf((hitB as f64)-b)));
        i+=1;
    }
    logNum("Largest shadow endpoint difference um %ld\n\0",(worst*1000000.0) as i64);
    if !(worst<0.0005){finish(228);}
    puts(cs("PASS reversed finite shadow segments preserve both biased endpoints within 0.5 mm\0"));
}
fn volumeHits(ray:Joint)->i64{
    let eye=joint(eyeX,eyeY,eyeZ);
    var hits:i64=0;var i:i64=0;
    while i<buffered{
        let a=coatPos(i);let e=vectorTo(a,coatPos(i+1));let f=vectorTo(a,coatPos(i+2));i+=3;
        let h=jcross(ray,f);let det=jdot(e,h);
        if absf(det)<0.0000001{continue;}
        let s=vectorTo(a,eye);let u=jdot(s,h)/det;
        let q=jcross(s,e);let v=jdot(ray,q)/det;
        if u>0.0 && v>0.0 && u+v<1.0 && jdot(f,q)/det>0.0{hits+=1;}
    }
    return hits;
}
fn testVolumeHull(){
    testEmberFlight();
    testEmberExposure();
    var flames:Plume[3];
    flames[0]=Plume{x:1.0,y:0.0,z:0.0,r:0.2,h:1.0,b:0.0,smoke:false,seed:0.0,drift:0.0};
    flames[1]=flames[0];flames[1].x=4.0;flames[1].r=0.4;
    flames[2]=flames[1];flames[2].x=99.0;flames[2].smoke=true;
    let source=flameLight(flames[..],0.0);
    if absf(source.power-0.6)>0.00001 || absf(source.center.x-3.0)>0.00001 || absf(source.center.y-0.31)>0.00001{finish(234);}
    let dark=flameLight(flames[2..3],0.0);
    if dark.power!=0.0 || jlength(dark.center)!=0.0{finish(234);}
    puts(cs("PASS area-weighted flame light centroid and non-emitting smoke\0"));
    flames[0].b= -0.5;flames[0].drift=0.36;
    packPlume(255,flames[0]);
    let bounds=gasRecords[..];
    if absf((bounds[4080] as f64)-(0.7498-sqrt(0.1025)))>0.00001 || absf((bounds[4085] as f64)-(0.1802+sqrt(0.0724)))>0.00001{finish(234);}
    if absf((bounds[4088] as f64)-0.75)>0.00001 || absf((bounds[4090] as f64)-0.18)>0.00001{finish(234);}
    puts(cs("PASS reflected plume bounds and slanted center at maximum capacity\0"));
    let zero=joint(0.0,0.0,0.0);
    let start=PlumeMotion{position:zero,velocity:zero,clock:0.0,ready:false};
    let a=followSource(start,joint(2.0,3.0,1.0),1.0);
    let b=followSource(a,joint(2.1,3.1,0.9),1.02);
    let trail=plumeDrift(b.velocity,zero,1.0);
    let still=plumeDrift(b.velocity,b.velocity,1.0);
    if trail.x>=0.0 || trail.z<=0.0 || trail.y>=1.0 || jlength(vectorTo(still,joint(0.0,1.0,0.0)))>0.000001{finish(234);}
    let cut=followSource(b,zero,1.03);let reset=followSource(b,a.position,0.5);
    if jlength(cut.velocity)>0.0 || jlength(reset.velocity)>0.0{finish(234);}
    puts(cs("PASS plume inertia, relative wind, teleport and time reset\0"));
    let oldX=eyeX;let oldY=eyeY;let oldZ=eyeZ;
    let oldCount=countV;let oldBuffered=buffered;
    eyeX=0.1;eyeY=0.32;eyeZ= -2.0;
    viewAxes[0]=joint(1.0,0.0,0.0);viewAxes[1]=joint(0.0,-1.0,0.0);viewAxes[3]=joint(0.0,0.0,1.0);
    let oldYaw=yaw;let oldPitch=pitch;let oldRays=plumeRays;let oldStart=fireStart;
    plumeRays=true;pitch=0.0;
    var turn:i64=0;while turn<2{
        yaw=(turn as f64)*3.141592654;countV=0;buffered=0;
        plumes[0]=flames[0];plumes[1]=flames[1];plumes[1].z=6.0;plumeCount=2;
        flushFire();
        if reflectedCount!=2 || gasRecords[..][8]!=0.75 || gasRecords[..][24]!=4.0 || gasRecords[..][26]!=6.0{finish(234);}
        if turn==0 && !plumes[..][1].smoke{finish(234);}
        if turn==1 && plumes[..][0].x!=1.0{finish(234);}
        turn+=1;
    }
    flushFire();if reflectedCount!=0{finish(234);}
    yaw=oldYaw;pitch=oldPitch;plumeRays=oldRays;fireStart=oldStart;
    puts(cs("PASS stable flame reflection records across camera reversal, smoke sorting and empty frames\0"));
    let lo=joint(-1.0,-1.0,-1.0);let hi=joint(1.0,1.0,1.0);
    countV=0;buffered=0;volumeBox(lo,hi,1.0,2.0);
    if buffered!=6 || volumeHits(joint(0.38,0.09,1.0))!=1{finish(234);}
    eyeX=2.0;eyeY=3.0;buffered=0;volumeBox(lo,hi,1.0,2.0);
    if buffered!=18 || volumeHits(joint(-1.0,-1.4,1.0))!=1{finish(235);}
    eyeX=0.0;eyeY=0.0;eyeZ=0.0;buffered=0;volumeBox(lo,hi,1.0,2.0);
    if buffered!=6 || volumeHits(joint(-0.2,0.11,1.0))!=1{finish(236);}
    var i:i64=0;while i<buffered{
        let p=coatPos(i);if absf(p.z-volumeNear)>0.000001{finish(237);}i+=1;
    }
    eyeX=1.01;buffered=0;volumeBox(lo,hi,1.0,2.0);
    if volumeHits(joint(-0.3,0.15,1.0))!=1 || volumeHits(joint(-0.04,-0.1,1.0))!=1 || volumeHits(joint(0.1,0.1,1.0))!=0{finish(238);}
    let root=joint(0.13,-1.2,0.46);let axis=joint(1.61,2.73,-1.05);
    var angle:i64=0;while angle<48{
        let a=0.07+(angle as f64)*2.399963;
        eyeX=4.0*cos(a);eyeY=3.1*sin(1.76*a);eyeZ=4.0*sin(a);
        buffered=0;shearedHull(root,axis,0.39);
        let eye=joint(eyeX,eyeY,eyeZ);
        var k:i64=1;while k<10{
            let f=(k as f64)*0.1;
            let p=offsetJoint(root,axis,f);
            let target=joint(p.x+0.19*cos(11.0*f),p.y,p.z+0.19*sin(11.0*f));
            if volumeHits(vectorTo(eye,target))!=1{finish(238);}
            k+=1;
        }
        angle+=1;
    }
    puts(cs("PASS single entry into a sheared plume for 432 oblique rays\0"));
    let center=offsetJoint(root,axis,0.5);
    let oldForward=viewAxes[..][3];let savedCaps=plumeCaps;
    angle=0;var checked:i64=0;
    while angle<48{
        let a=0.07+(angle as f64)*2.399963;
        let eye=joint(4.0*cos(a),3.1*sin(1.76*a),4.0*sin(a));
        eyeX=eye.x;eyeY=eye.y;eyeZ=eye.z;viewAxes[3]=unitJoint(vectorTo(eye,center));
        buffered=0;countV=0;
        if !plumeCap(center,axis,0.39) || buffered!=30{finish(234);}
        var k:i64=0;while k<72{
            let z=((k as f64)+0.5)/36.0-1.0;let r=sqrt(1.0-z*z);let phi=(k as f64)*2.399963;
            let p=joint(r*cos(phi),r*sin(phi),z);
            let target=plumeWorld(center,axis,0.39,p);
            if volumeHits(vectorTo(eye,target))!=1{finish(235);}
            checked+=1;k+=1;
        }
        angle+=1;
    }
    viewAxes[3]=oldForward;plumeCaps=savedCaps;
    eyeX=center.x;eyeY=center.y;eyeZ=center.z;buffered=0;
    if plumeCap(center,axis,0.39) || buffered!=0{finish(236);}
    eyeZ=center.z-0.4;
    if plumeCap(center,axis,0.39) || checked!=3456 || buffered!=0{finish(236);}
    puts(cs("PASS tangent caps cover 3456 sheared sphere rays exactly once with near fallback\0"));
    countV=oldCount;buffered=oldBuffered;eyeX=oldX;eyeY=oldY;eyeZ=oldZ;
    puts(cs("PASS single volume entry outside, inside and across a clipped face\0"));
}
fn testEmberFlight(){
    let start=joint(0.1,0.2,0.3);let launch=joint(3.0,2.0,-0.5);
    var e=Ember{origin:start,initial:launch,air:joint(-2.0,0.0,1.0),birth:1.0,life:1.4,drag:3.0,radius:0.01};
    let a=emberPose(e,1.0);let b=emberPose(e,1.5);let c=emberPose(e,2.0);let d=emberPose(e,3.0);
    if jlength(vectorTo(a.p,start))>0.000001 || jlength(vectorTo(a.v,launch))>0.000001{finish(234);}
    if c.v.x>=0.0 || c.v.y>=0.0 || c.v.z<=0.0 || b.heat<=c.heat || d.heat!=0.0{finish(234);}
    e.origin=b.p;e.initial=b.v;e.birth=1.5;
    let split=emberPose(e,2.0);
    if jlength(vectorTo(split.p,c.p))>0.00001 || jlength(vectorTo(split.v,c.v))>0.00001{finish(234);}
    if absf(dragDecay(1.0)-0.36787944117)>0.000001{finish(234);}
    puts(cs("PASS ember launch, drag, cooling, gravity and split trajectory agreement\0"));
}
fn testProjectorGrid(count:i64){
    buildLightGrid();
    var slots:i64=0;var samples:i64=0;var i:i64=0;
    while i<972{
        let mask=lightRecords[..][3100+i] as i64;
        if mask<0 || mask>511{finish(244);}
        var k:i64=0;while k<9{
            if (mask&(1<<k))!=0{
                let x=i%18-2+k%3;let z=(i/18)%18-2+k/3;
                if x<0 || x>=16 || z<0 || z>=16 || projectValue(x+16*z,3)<=0.0{finish(245);}
                slots+=1;
            }
            k+=1;
        }
        i+=1;
    }
    i=0;while i<256{
        let id=i;i+=1;
        if projectValue(id,3)<=0.0{continue;}
        let x=projectValue(id,0);let z=projectValue(id,2);
        let dx=projectValue(id,4);let dz=projectValue(id,5);let radius=projectValue(id,6);
        var j:i64=0;while j<6{
            var y=0.0;
            if j==1{y=0.0001;}if j==2{y=2.9999;}if j==3{y=3.0;}
            if j==4{y=3.0001;}if j==5{y=7.0;}
            var layer:i64=0;if y>0.0{layer=1;}if y>3.0{layer=2;}
            let h=projectValue(id,1)-y;
            var k:i64=0;while k<17{
                let angle=0.3926990817*(k as f64);
                var extent=radius*0.99999;if k==16{extent=0.0;}
                let px=x+h*(dx+extent*cos(angle));let pz=z+h*(dz+extent*sin(angle));
                let col=floor((px-44.0)/2.5) as i64;let row=floor((pz+61.0)/2.5) as i64;
                let u=id%16-col+1;let v=id/16-row+1;
                if u<0 || v<0 || u>2 || v>2{finish(246);}
                let mask=lightRecords[..][3100+324*layer+18*(row+1)+col+1] as i64;
                if (mask&(1<<(3*v+u)))==0{finish(247);}
                samples+=1;k+=1;
            }
            j+=1;
        }
    }
    if slots<=0 || samples!=(count-2)*102{finish(248);}
    logNum("Projectors %ld\0",count);logNum(" candidates across 972 cells %ld\0",slots);
    logNum(" covered samples %ld\n\0",samples);
}

fn testSkinRows(){
    let oldCount=jobCount;let oldEnd=terrainEnd;let oldReuse=reuseSkin;
    jobCount=48;terrainEnd=0;reuseSkin=false;
    var i:i64=0;while i<48{
        skinJobs[i]=SkinJob{first:303,count:118803,output:420000+i*118803,palette:paletteBase+37*i};i+=1;
    }
    if skinRows(0)!=48 || skinRows(47)!=1{finish(241);}
    terrainEnd=17;if skinRows(0)!=17 || skinRows(17)!=31{finish(241);}
    reuseSkin=true;i=0;while i<reuseLimit{reuseJob[i]=false;i+=1;}
    reuseJob[5]=true;if skinRows(0)!=5 || skinRows(6)!=11{finish(241);}
    reuseJob[5]=false;skinJobs[7].palette+=1;if skinRows(0)!=7{finish(241);}
    skinJobs[7].palette-=1;skinJobs[11].first+=3;if skinRows(0)!=11{finish(241);}
    skinJobs[8].output+=3;if skinRows(0)!=8{finish(241);}
    skinJobs[2].count-=3;if skinRows(0)!=2{finish(241);}
    let prior=stridedSkin;stridedSkin=true;jobCount=8;terrainEnd=0;reuseSkin=false;
    i=0;while i<8{
        skinJobs[i]=SkinJob{first:815106,count:6744,output:600000+i*6816,palette:paletteBase+4*i};i+=1;
    }
    if skinRows(0)!=8 || skinRows(3)!=5{finish(241);}
    stridedSkin=false;if skinRows(0)!=1{finish(241);}stridedSkin=true;
    skinJobs[6].output+=3;if skinRows(0)!=6{finish(241);}skinJobs[6].output-=3;
    terrainEnd=4;if skinRows(0)!=4{finish(241);}terrainEnd=0;
    reuseSkin=true;reuseJob[3]=true;if skinRows(0)!=3{finish(241);}reuseJob[3]=false;
    skinJobs[1].output=606741;if skinRows(0)!=1{finish(241);}
    skinJobs[1].output=606817;if skinRows(0)!=1{finish(241);}
    stridedSkin=prior;
    puts(cs("PASS strided skin groups preserve CPU gaps and reject overlaps, partial triangles, cache hits and barriers\0"));
    jobCount=oldCount;terrainEnd=oldEnd;reuseSkin=oldReuse;
    puts(cs("PASS independent skin rows, palette stride changes, terrain barrier, reuse and mesh gaps\0"));
}
fn testHitLayout(){
    let oldBase=dynamicBase;let oldEnd=movingEnd;let oldJobs=jobCount;
    let oldCompact=compactHits;compactHits=true;
    if hitTriangle(3,0)!=1 || hitTriangle(303,0)!=101 || hitTriangle(903,600)!=101{finish(241);}
    if hitTriangle(933,600)!=111{finish(241);}
    dynamicBase=600;movingEnd=333;jobCount=2;
    skinJobs[0]=SkinJob{first:3,count:30,output:903,palette:0};
    skinJobs[1]=SkinJob{first:33,count:30,output:933,palette:4};
    rememberHitLayout();
    if lastHitOutput[0]!=303 || lastHitOutput[1]!= -1{finish(241);}
    dynamicBase=0;movingEnd=363;jobCount=1;skinJobs[0].output=333;
    rememberHitLayout();if lastHitOutput[0]!=333{finish(241);}
    var p:f32[4];p[0]=1.0;p[1]=0.0;p[2]=0.0;p[3]=0.0;
    beginReuse(0);sameRig(0,1,333,0,p[..]);rememberHitLayout();
    p[0]=0.5;beginReuse(600);sameRig(0,1,933,0,p[..]);
    if lastHitOutput[0]!= -1{finish(241);}
    jobCount=0;rememberHitLayout();if lastHitOutput[0]!= -1{finish(241);}
    compactHits=false;if hitTriangle(903,600)!=301{finish(241);}
    compactHits=oldCompact;dynamicBase=oldBase;movingEnd=oldEnd;jobCount=oldJobs;
    puts(cs("PASS shared hit rows, suffix offsets, moved poses, skipped submission and empty stream\0"));
}

// Use the two opposing bind boxes from testPoseBounds. The terrain
// displacement must replace bone Y, while the cover retains local height.
fn testDisplacedBounds(){
    let oldClip=clipGround;let oldEnd=terrainEnd;let oldKind=natureKind;
    let oldPeak=deepestTrack;let oldTile=tileDepression;
    clipGround=true;terrainEnd=0;var i:i64=0;
    while i<16{rows[22+12*i]=0.0;i+=1;}
    rows[22]=0.25;rows[22+12*15]=0.875;
    tileDepression=trackDepthLimit();deepestTrack=tileDepression;
    if tileDepression!=0.875 || absf(groundAmplitude()-5.82)>0.000000001{finish(253);}
    rows[11]=3.0;rows[23]=3.0;
    natureKind=1;poseBox(0,17,0);
    let bounds=posedBoxes[..];
    if bounds[3]<0.0 || absf((bounds[1] as f64)+0.4375)>0.00001 || (bounds[4] as f64)<groundAmplitude()+0.4375{finish(253);}
    natureKind=5;poseBox(0,2,0);
    if posedBoxes[..][3]>=0.0{finish(253);}
    terrainEnd=1;poseBox(0,2,0);
    if posedBoxes[..][3]<0.0 || absf((posedBoxes[..][1] as f64)-2.5625)>0.00001{finish(253);}
    let grid=terrainGrid;
    beginTerrain(0.0,0.0,1,1,1,1.0);if deepestTrack!=0.0{finish(253);}
    terrainGrid=grid;deepestTrack=oldPeak;tileDepression=oldTile;
    natureKind=oldKind;clipGround=oldClip;terrainEnd=oldEnd;
    puts(cs("PASS terrain height replacement, last track, cover offset, missing grid and reset\0"));
}

fn testLampWalls(){
    testWallIndex();
    var v:f32[72];var j:i64=0;
    while j<6{
        let k=j*12;v[k]= -3.0;v[k+1]= -2.0;v[k+2]=5.0;v[k+11]=0.0;
        if j==1 || j==4 || j==5{v[k]=3.0;}
        if j==2 || j==3 || j==5{v[k+1]=2.0;}
        j+=1;
    }
    wallCount=0;scanLampWalls(v[..],3);if wallCount!=0{finish(228);}
    scanLampWalls(v[..],6);if wallCount!=1{finish(228);}
    let b=lampWalls[..][0];let p=joint(0.0,0.0,0.0);
    if b.swap || wallScore(b,p,joint(0.0,0.0,10.0))<=0.0{finish(228);}
    if wallScore(b,p,joint(6.0,0.0,10.0))!=0.0 || wallScore(b,p,joint(0.0,0.0,4.0))!=0.0{finish(228);}
    v[47]= -3.0;scanLampWalls(v[..],6);v[47]=0.0;
    v[62]=5.01;scanLampWalls(v[..],6);v[62]=5.0;
    v[60]=2.0;scanLampWalls(v[..],6);v[60]=3.0;
    if wallCount!=1{finish(228);}
    j=0;while j<6{let k=j*12;v[k+2]=v[..][k];v[k]=5.0;j+=1;}
    scanLampWalls(v[..],6);let side=lampWalls[..][1];
    if wallCount!=2 || !side.swap || wallScore(side,p,joint(10.0,0.0,0.0))<=0.0{finish(228);}
    wallCount=lampWalls.len;scanLampWalls(v[..],6);if wallCount!=lampWalls.len{finish(228);}
    wallCount=0;
    puts(cs("PASS opaque lamp walls, both axes, partial faces, gaps, glass, edges and capacity\0"));
}

fn testWallIndex(){
    let p=joint(0.0,0.0,0.0);
    wallCount=0;indexWalls();if rankWalls(p,p)!= -1{finish(228);}
    while wallCount<lampWalls.len{
        let i=wallCount;let z=((i*71)%113-56) as f64;
        lampWalls[i]=LampWall{u:((i*3)%37-18) as f64,y:2.0,z:z,w:3.0,h:4.0,swap:i%3==0};
        wallCount+=1;
    }
    indexWalls();var j:i64=0;while j<512{
        let a=joint(((j*19)%127-63) as f64,1.0,((j*11)%121-60) as f64);
        let b=joint(((j*23)%131-65) as f64,3.0,((j*7)%89-44) as f64);
        if rankWalls(a,b)!=scanWallScores(a,b){finish(228);}j+=1;
    }
    wallCount=2;
    lampWalls[0]=LampWall{u:4.0,y:0.0,z:4.0,w:2.0,h:2.0,swap:true};
    lampWalls[1]=LampWall{u:4.0,y:0.0,z:4.0,w:2.0,h:2.0,swap:false};
    indexWalls();
    if rankWalls(p,joint(8.0,0.0,8.0))!=0 || rankWalls(p,joint(4.0,0.0,4.0))!= -1{finish(228);}
    wallCount=0;if rankWalls(p,joint(8.0,0.0,8.0))!= -1{finish(228);}indexWalls();
    puts(cs("PASS indexed lamp walls match full selection on 512 segments, empty ranges, ties and endpoints\0"));
}

fn checkLoft(){
    let old=smoothVanes;let saved=countV;let before=buffered;let attached=modelOn;
    smoothVanes=true;modelOn=false;buffered=0;countV=0;
    armorShell(joint(0.0,0.0,0.0));
    if buffered!=3936 || countV!=3936 || plainSurface(data[..],3,0,0.0) || transmittingMesh(data[..],buffered){finish(238);}
    var i:i64=0;while i<buffered{
        let p=coatPos(i);let a=vectorTo(p,coatPos(i+1));let b=vectorTo(p,coatPos(i+2));
        if jlength(jcross(a,b))<0.0000001{finish(238);}
        let k=i*12;
        if data[..][k+3]< -15.0{
            let n=joint(data[..][k+8] as f64,data[..][k+9] as f64,data[..][k+7] as f64);
            if absf(jlength(n)-1.0)>0.00001 || jdot(n,jcross(a,b))<=0.0{finish(238);}
        }
        i+=3;
    }
    i=0;while i<20{
        if jlength(vectorTo(coatPos(i*120),coatPos(i*120+116)))>0.000001{finish(238);}
        i+=1;
    }
    i=0;while i<1000{
        let u=(i as f64)*0.00198-0.99;let v=((i*43)%1000) as f64*0.00198-0.99;
        let code= -((loftUV(u,v) as f32) as f64);let slotNumber=floor(code*0.5);
        if absf((slotNumber-8.0)/2048.0-1.0-u)>0.00025 || absf(code-2.0*slotNumber-1.0-v)>0.00051{finish(238);}
        i+=1;
    }
    countV=0;buffered=0;armorHardware(joint(0.0,0.0,0.0));
    if buffered!=2808 || countV!=2808{finish(238);}
    i=0;while i<buffered{
        let p=coatPos(i);let a=vectorTo(p,coatPos(i+1));let b=vectorTo(p,coatPos(i+2));
        if jlength(jcross(a,b))<0.0000001{finish(238);}i+=3;
    }
    i=0;while i<512{
        let gain=armorPower(i%8,(i as f64)*0.031);
        if gain<0.8 || gain>1.2 || gain*0.86*2.29<=1.43{finish(238);}i+=1;
    }
    puts(cs("PASS shoulder hardware triangles and emissive classification through the pulse cycle\0"));
    smoothVanes=old;modelOn=attached;buffered=before;countV=saved;
    puts(cs("PASS loft seam closure, triangle area, normals, packed coordinates and GPU surface selection\0"));
}

fn checkDocks(){
    let saved=countV;let oldBuffer=buffered;let origin=joint(0.0,0.0,0.0);
    var id:i64=1;while id<=7{
        var w=1.52;var d=0.92;var h=0.249;
        if id==5{w=1.0;d=1.0;h=0.113;}
        if id>=6{w=0.89;d=0.89;h=0.101;}
        countV=0;buffered=0;dockBody(origin,w,d,h);
        let chassis=buffered;dockSignal(origin,w,d,h,id);
        if buffered-chassis!=72 || buffered!=countV || surfaceMode!=0.0{finish(238);}
        var j:i64=0;while j<buffered{
            let p=coatPos(j);let q=coatPos(j+1);let r=coatPos(j+2);
            let area=jcross(vectorTo(p,q),vectorTo(p,r));
            if !(jlength(area)>0.00000001){finish(238);}
            var k=j;while k<j+3{
                let v=coatPos(k);let mode=data[..][k*12+11];
                if absf(v.x)>w*0.5+0.00001 || absf(v.z)>d*0.5+0.00001{finish(238);}
                if j>=chassis{
                    if mode!= -0.25 || !(area.y>0.0) || absf(v.y-h+0.006)>0.000001{finish(238);}
                }else if mode== -0.25{finish(238);}
                k+=1;
            }
            j+=3;
        }
        id+=1;
    }
    countV=saved;buffered=oldBuffer;
    puts(cs("PASS seven pickup lights, chassis bounds, triangle areas, upward diffuser winding and material reset\0"));
}

fn testCranium(){
    let oldCount=countV;let oldBuffer=buffered;let oldMap=vertexMap;vertexMap=0;
    var level:i64=0;while level<3{
        var detail:i64=14;if level==1{detail=22;}if level==2{detail=32;}
        let m=detail+detail/2;let n=detail*2;let gape=0.013*(level as f64);
        countV=0;buffered=0;cranium(data[..],-1,0.0,0.0,0.0,gape,detail);
        if countV!=6*n*m || buffered==0{finish(175);}
        var j:i64=0;while j<buffered{
            let i=countV-buffered+j;let corner=i%6;
            var col=(i/6)%n;var row=i/(6*n);
            if corner>=1 && corner<=3{col+=1;}
            if corner>=2 && corner<=4{row+=1;}
            let expected=skullPoint(6.283185307*(col as f64)/(n as f64),3.141592654*((row as f64)/(m as f64)-0.5),gape);
            if !(jlength(vectorTo(expected,coatPos(j)))<0.000001){finish(175);}
            let k=j*12;
            let normal=joint(data[..][k+8] as f64,data[..][k+9] as f64,data[..][k+7] as f64);
            if !(absf(jlength(normal)-1.0)<0.00001){finish(175);}
            j+=1;
        }
        level+=1;
    }
    vertexMap=oldMap;countV=oldCount;buffered=oldBuffer;
    puts(cs("PASS rolling skull rings, row order, jaw displacement and unit normals at all three resolutions\0"));
}

fn testRigidStream(){
    let oldCount=countV;let oldBuffer=buffered;let oldMode=surfaceMode;
    let oldCPU=portalCPU;let oldStream=rigidStream;let oldBone=bindingA;
    let oldFrame=transforms[..][0];let oldChild=transforms[..][1];
    portalCPU=true;buffered=0;countV=0;standardSurface();steel();
    var i:i64=0;while i<128{
        let t=(i as f64)*0.051;
        worldRoot(4.0,1.3,-13.7,cos(t),sin(t));
        bendJoint(1,0,joint(0.31,1.37,0.0),sin(t),0.14*cos(t),t);bindRigid(i%2);
        var nx=sin(t);var ny=cos(t);var nz=t;
        if i==0{ny=0.0;}
        rigidStream=false;curved(0.21,t,0.83,nx,ny,nz);
        rigidStream=true;curved(0.21,t,0.83,nx,ny,nz);
        var k=i*24;while k<i*24+12{
            if data[..][k]!=data[..][k+12]{finish(174);}k+=1;
        }
        i+=1;
    }
    transforms[0]=oldFrame;transforms[1]=oldChild;bindRigid(oldBone);
    countV=oldCount;buffered=oldBuffer;surfaceMode=oldMode;portalCPU=oldCPU;rigidStream=oldStream;
    puts(cs("PASS all 12 rigid vertex attributes across 128 root and joint transforms including a zero normal\0"));
}

fn testPoseCorners(){
    let workers=rigWorkers;let prior=reuseCorners;let spacing=poseStride;
    let frame=poseFrames[..][0];let color=poseColors[..][0];let count=poseCounts[..][8];
    rigWorkers=1;poseFrames[0]=PoseFrame{x:1.0,z:2.0,c:0.6,s:0.8};
    rigMaterial(0,0.27,0.8,0.4,0.17);
    let chain=Chain{root:joint(0.23,1.66,0.01),hinge:joint(0.34,1.31,0.22),tip:joint(0.27,1.12,-0.15)};
    var i:i64=0;poseCounts[8]=0;
    while i<2{
        reuseCorners=i==1;
        cranium(data[..],0,0.2,0.5,-0.4,0.017,8);
        rigOval(data[..],0,0.71,0.08,-0.12,0.23,0.42,0.17,0.12,0.07,8);
        skinChain(data[..],0,chain,0.1,0.05,0.07,0.04,0.07,3,9);
        i+=1;
    }
    let size=6*16*12+240+324;
    if poseCounts[..][8]!=size*2{finish(175);}
    i=0;while i<size*12{
        if data[..][i]!=data[..][size*12+i]{logNum("Pose mismatch %ld\n\0",i);finish(175);}i+=1;
    }
    rigWorkers=0;poseStride=16;poseCounts[8]=4097;
    copyPoseVertex(data[..],0,3);
    i=0;while i<12{if data[..][i+12]!=data[..][4094*12+i]{finish(175);}i+=1;}
    if poseCounts[..][8]!=4098{finish(175);}
    poseCounts[8]=count;poseFrames[0]=frame;poseColors[0]=color;
    rigWorkers=workers;poseStride=spacing;reuseCorners=prior;
    puts(cs("PASS 1716 posed vertices match all 12 lanes across skull, oval, limb and serial page reuse\0"));
}

fn testEyePatch(){
    let oldCount=poseCounts[..][8];let oldWorkers=rigWorkers;let prior=reuseCorners;
    let tr=poseFrames[..][0];let color=poseColors[..][0];rigWorkers=1;
    poseFrames[0]=PoseFrame{x:0.0,z:0.0,c:1.0,s:0.0};
    let e=EyePatch{center:joint(0.0,0.0,0.0),width:0.084,height:0.064,depth:0.106,tilt:0.32,sweep:0.48};
    var phase:i64=0;while phase<=100{
        let blink=(phase as f64)*0.01;
        var k:i64=0;while k<24{
            if eyeLevel(k,16,blink)>eyeLevel(k+1,16,blink){finish(174);}k+=1;
        }
        let u=0.36;let v=eyeLevel(9,16,blink);let n=unitJoint(eyeNormal(e,u,v));
        let du=vectorTo(eyePosition(e,u-0.00001,v),eyePosition(e,u+0.00001,v));
        let dv=vectorTo(eyePosition(e,u,v-0.00001),eyePosition(e,u,v+0.00001));
        if !(absf(jdot(n,unitJoint(du)))<0.00001 && absf(jdot(n,unitJoint(dv)))<0.00001){finish(174);}
        if phase%10==0 || phase==99{
            let look=joint(-0.22,0.21,0.0);let span=6*15;var rows:i64=16;if phase==100{rows=8;}
            poseCounts[8]=0;reuseCorners=false;eyePatch(data[..],0,e,look,blink,16,8);
            reuseCorners=true;eyePatch(data[..],0,e,look,blink,16,8);
            let count=span*rows;if poseCounts[..][8]!=2*count{finish(174);}
            var i:i64=0;while i<count{
                let b=i*12;
                var j:i64=0;while j<12{
                    if data[..][b+j]!=data[..][b+j+count*12]{finish(174);}j+=1;
                }
                let tag=data[..][b+11] as f64;let grainV=data[..][b+10] as f64;
                let visible=phase<100 && i>=4*span && i<12*span;
                if visible!=(tag< -1.25) || (visible && (absf(tag+1.32)>=0.0625 || absf(grainV+0.431)>=0.017)){finish(174);}
                if i>=span && i%span==0 && jlength(vectorTo(coatPos(i),coatPos(i-span+2)))>0.0000001{finish(174);}
                i+=1;
            }
        }
        phase+=1;
    }
    poseCounts[8]=oldCount;poseFrames[0]=tr;poseColors[0]=color;rigWorkers=oldWorkers;reuseCorners=prior;
    puts(cs("PASS eye patch blink ordering, lid closure, iris bounds, analytic normals and shared corners\0"));
}

fn testModulePacking(){
    if !shaderFits(shaderWords,0) || shaderFits(shaderWords,1) || shaderFits(shaderWords+1,0){finish(71);}
    if !shaderFits(shaderWords-4096,1024) || shaderFits(shaderWords-4095,1024) || shaderFits(0,1025){finish(71);}
    let oldBase=codeBase;let oldCursor=cursor;let oldWords=words;let oldCount=literalCount;
    codeBase=record(0);cursor+=4*shaderWords;if cursor>recordCapacity{finish(90);}
    var count:i64=0;while count<=1024{
        words=0;literalCount=0;word(0x07230203);word(0x00010000);
        var i:i64=0;while i<count{
            if lit(i as f64)!=4096+i || lit(i as f64)!=4096+i{finish(71);}i+=1;
        }
        let length=shaderWords-4*count-2;
        i=0;while i<length{word(37*i+8192);i+=1;}
        put(codeBase+4*shaderWords,0x55aa55aa);packConstants(2);
        if words!=shaderWords || get(codeBase)!=0x07230203 || get(codeBase+4)!=0x00010000 || get(codeBase+4*words)!=0x55aa55aa{finish(71);}
        i=0;while i<count{
            let at=codeBase+8+16*i;
            if get(at)!=262187 || get(at+4)!=3 || get(at+8)!=4096+i || get(at+12)!=(literals[..][i] as i64){finish(71);}
            i+=1;
        }
        i=0;while i<length{if get(codeBase+4*(2+count*4+i))!=37*i+8192{finish(71);}i+=1;}
        if count==0{count=1;}else{count*=2;}
    }
    clearRecord(oldCursor,cursor-oldCursor);
    cursor=oldCursor;codeBase=oldBase;words=oldWords;literalCount=oldCount;
    puts(cs("PASS exact-fit SPIR-V packing, duplicate constants, overlapping body, guard and overflow checks\0"));
}

fn testEyeMaterials(){
    let oldBase=basePipe;let oldFull=hdrPipeline;let oldFlag=frameEyes;
    basePipe=13;hdrPipeline=17;frameEyes=false;poseEyes[0]=true;collectEyeMaterials();
    if framePipeline()!=17{finish(174);}
    frameEyes=false;collectEyeMaterials();if framePipeline()!=13{finish(174);}
    poseEyes[2]=true;collectEyeMaterials();collectEyeMaterials();
    if framePipeline()!=17 || poseEyes[..][2]{finish(174);}
    frameEyes=false;basePipe=0;if framePipeline()!=17{finish(174);}
    basePipe=oldBase;hdrPipeline=oldFull;frameEyes=oldFlag;
    puts(cs("PASS eye material collection, frame reset, multiple pose groups and full pipeline fallback\0"));
}

fn testRigidPanes(){
    let oldKind=natureKind;natureKind=0;
    beginPaneBounds(0);paneParts[0]=0;
    var i:i64=4;while i<28{rows[i]=0.0;i+=1;}
    rows[4]= -2.0;rows[6]=0.5;rows[7]= -4.0;rows[16]=1.0;rows[19]=3.0;
    i=0;while i<6{
        collectPaneCorner(0,i%3,i/3,true,true,joint((i%3) as f64,1.0,2.0));i+=1;
    }
    if rigidPaneBounds(0,1) || boundCount!=0 || !rigidPaneBounds(0,2) || boundCount!=2{finish(228);}
    if absf(lampClearance(joint(0.0,0.0,0.0))-2.975)>0.000001{finish(228);}
    if paneBounds[..][0].lo.x> -7.019 || paneBounds[..][1].hi.x<5.019{finish(228);}
    i=0;while i<360{
        let angle=(i as f64)*0.01745329252;let c=cos(angle);let s=sin(angle);
        rows[4]=c as f32;rows[6]=s as f32;rows[12]=(-s) as f32;rows[14]=c as f32;
        beginPaneBounds(0);if !rigidPaneBounds(0,2){finish(228);}
        let b=paneBounds[..][0];var j:i64=0;while j<3{
            let x=(j as f64)*c+2.0*s-4.0;let z=2.0*c-(j as f64)*s;
            if x<b.lo.x || x>b.hi.x || z<b.lo.z || z>b.hi.z{finish(228);}
            j+=1;
        }
        i+=1;
    }
    puts(cs("PASS rotated pane bounds contain all corners at 360 orientations\0"));
    beginPaneBounds(127);if rigidPaneBounds(0,2) || boundCount!=127{finish(228);}
    beginPaneBounds(0);natureKind=6;if rigidPaneBounds(0,2){finish(228);}
    natureKind=oldKind;
    collectPaneCorner(0,0,1,true,true,joint(0.0,0.0,0.0));
    collectPaneCorner(0,1,0,true,true,joint(0.0,0.0,0.0));
    if paneParts[..][0]>=0{finish(228);}
    paneParts[0]=0;panePoses=0;
    puts(cs("PASS independent pane joints, open aperture, mirrored scale, invalid palette, warp and capacity fallback\0"));
}

fn testBill(){
    let oldCount=countV;let oldBuffer=buffered;let attached=modelOn;let bind=bindingMesh;
    modelOn=false;bindingMesh=false;buffered=0;countV=0;
    let head=joint(-0.46,1.81,-0.64);let pivot=joint(head.x-0.168,head.y-0.112,head.z-0.126);
    wardenBill(head,0.0);
    if countV!=3840 || buffered!=3840 || transmittingMesh(data[..],buffered){finish(237);}
    var i:i64=0;while i<3840{
        let a=coatPos(i);let b=coatPos(i+1);let c=coatPos(i+2);
        let faceN=jcross(vectorTo(a,b),vectorTo(a,c));
        if !(jlength(faceN)>0.00000001){finish(237);}
        var j:i64=0;var avg=joint(0.0,0.0,0.0);while j<3{
            let k=(i+j)*12;
            let n=joint(data[..][k+8] as f64,data[..][k+9] as f64,data[..][k+7] as f64);
            if !(absf(jlength(n)-1.0)<0.00001){finish(237);}
            avg=offsetJoint(avg,n,1.0);j+=1;
        }
        if !(jdot(avg,faceN)>0.0){logNum("Inverted shell vertex %ld\n\0",i);finish(237);}
        i+=3;
    }
    let tip=coatPos(1861);let upper=coatPos(3781);
    let motion=billHinge(head,0.53);let open=transformed(motion,tip);
    if jlength(vectorTo(pivot,transformed(motion,pivot)))>0.0000001 || tip.y-open.y<0.28{finish(237);}
    if absf(jlength(vectorTo(pivot,tip))-jlength(vectorTo(pivot,open)))>0.0000001{finish(237);}
    countV=0;buffered=0;wardenBill(head,0.53);
    if jlength(vectorTo(open,coatPos(1861)))>0.000001 || jlength(vectorTo(upper,coatPos(3781)))>0.000001{finish(237);}
    countV=oldCount;buffered=oldBuffer;modelOn=attached;bindingMesh=bind;
    puts(cs("PASS closed bill shells, winding, normals, fixed hinge, jaw arc and stationary upper bill\0"));
}

fn testEmberExposure(){
    let oldCount=countV;let oldBuffer=buffered;let attached=modelOn;let mode=surfaceMode;let uv=density;
    let previous=shutterTrails;modelOn=false;shutterTrails=true;buffered=0;countV=0;
    let eye=joint(0.0,0.0,0.0);let start=joint(0.0,0.0,2.0);
    var e=Ember{origin:start,initial:joint(8.0,1.0,0.0),air:eye,birth:1.0,life:1.0,drag:2.0,radius:0.01};
    drawEmber(e,1.0);
    if countV!=12{finish(234);}
    var i:i64=0;var center=eye;
    while i<12{
        let p=coatPos(i);
        if !(absf(jlength(vectorTo(start,p))-0.01)<0.000001) || data[..][i*12+11]!= -0.25{finish(234);}
        center=offsetJoint(center,p,1.0/12.0);i+=1;
    }
    if jlength(vectorTo(center,start))>0.000001{finish(234);}
    emberExposure(e,1.0,eye);emberExposure(e,2.0,eye);
    exposureStrip(eye,start,joint(0.0,0.0,3.0),0.01,start,1.0);
    if countV!=12{finish(234);}
    surfaceMode=0.17;density=18.0;
    exposureStrip(eye,joint(-0.2,0.0,1.9),start,0.01,joint(2.0,1.0,0.5),0.5);
    if countV!=18 || surfaceMode!=0.17 || density!=18.0{finish(234);}
    if jlength(vectorTo(coatPos(12),joint(-0.21,-0.01,1.9)))>0.000001 || jlength(vectorTo(coatPos(17),joint(0.01,0.01,2.0)))>0.000001{finish(234);}
    if data[..][148]!=1.0 || data[..][154]!=20.0 || data[..][155]!=6.0 || data[..][213]!=21.0{finish(234);}
    emberExposure(e,1.003,eye);
    if countV!=24 || data[..][226]>2.5 || data[..][220]>1.19{finish(234);}
    shutterTrails=previous;countV=oldCount;buffered=oldBuffer;modelOn=attached;surfaceMode=mode;density=uv;
    puts(cs("PASS instantaneous spark radius and centroid, depth-varying exposure, birth, expiry and axial motion\0"));
}

// Compare both edge polylines to the same densely sampled profile. Use
// physical distance to the nearest point of each chord, including the cap.
fn edgeDistance2(p:Joint,a:Joint,b:Joint)->f64{
    let axis=vectorTo(a,b);let distance=vectorTo(a,p);
    let f=clamp(jdot(distance,axis)/maxf(0.000000000001,jdot(axis,axis)),0.0,1.0);
    let error=offsetJoint(distance,axis,-f);return jdot(error,error);
}
fn ribbonError(span:Joint,widthQ:f64,curl:f64,n:i64,phase:f64,rounded:bool)->Joint{
    let base=joint(0.0,0.0,0.0);let arch=minf(0.44,widthQ*1.22+0.19*jlength(span));
    var rings:VaneRing[13];roundTips=rounded;
    var i:i64=0;while i<=n{
        rings[i]=vaneRing(base,span,widthQ,curl,phase,arch,i,n);
        if i>0 && (!(rings[..][i].v>rings[..][i-1].v) || !(rings[..][i].t>rings[..][i-1].t)){finish(237);}
        i+=1;
    }
    let tip=rings[..][n];
    if tip.t!=1.0 || tip.v>=1.0 || jlength(vectorTo(tip.shaft,span))>0.000001{finish(237);}
    roundTips=false;
    var total=0.0;var endError=0.0;var peak=0.0;
    i=1;while i<1024{
        let ref=vaneRing(base,span,widthQ,curl,phase,arch,i,1024);
        var left=edgeDistance2(ref.left,tip.left,tip.shaft);var right=edgeDistance2(ref.right,tip.right,tip.shaft);
        var j:i64=0;while j<n{
            let a=rings[..][j];let b=rings[..][j+1];
            left=minf(left,edgeDistance2(ref.left,a.left,b.left));
            right=minf(right,edgeDistance2(ref.right,a.right,b.right));j+=1;
        }
        total+=left+right;if i>=896{endError+=left+right;peak=maxf(peak,maxf(left,right));}
        i+=1;
    }
    return joint(total,endError,peak);
}
fn testRibbonTips(){
    let old=roundTips;var pass:i64=0;var control=0.0;var full=0.0;var worst=0.0;
    while pass<2{
        var all=0.0;var edge=0.0;var peak=0.0;var i:i64=0;while i<48{
            let phase=(i as f64)*2.399963;
            var span=joint(2.51,0.61,0.36);var w=0.168;var curl= -1.62;var n:i64=12;
            if i%4==1{span=joint(-3.17,2.4,-0.3);}
            if i%4==2{span=joint(0.62,-0.18,0.0);w=0.111;curl=0.45;n=6;}
            if i%4==3{span=joint(0.022,-0.21,-0.032);w=0.057;curl=0.032;n=6;}
            let delta=ribbonError(span,w,curl,n,phase,pass==1);
            all+=delta.x;edge+=delta.y;peak=maxf(peak,delta.z);i+=1;
        }
        logNum("Rounded ribbon %ld\0",pass);
        logNum(" edge RMS um %ld\0",(sqrt(all/(48.0*2046.0))*1000000.0) as i64);
        logNum(" tip RMS um %ld\0",(sqrt(edge/(48.0*256.0))*1000000.0) as i64);
        logNum(" tip peak um %ld\n\0",(sqrt(peak)*1000000.0) as i64);
        if pass==0{control=edge;full=all;worst=peak;}else if !(edge<control && all<full && peak<worst){finish(237);}
        pass+=1;
    }
    roundTips=old;
    puts(cs("PASS ribbon station order, fixed endpoints, cap area and edge error across 48 profiles\0"));
}

fn testSceneCopies(){
    let old=copyRegion;let prior=cursor;copyRegion=record(0);
    wide(copyRegion+240,34567);wide(copyRegion+248,12345);
    var n:i64=0;var i:i64=0;
    while i<maxCopyRanges{
        let first=300+i*63;
        if appendSceneRange(n,first,first)!=n{finish(244);}
        n=appendSceneRange(n,first,first+3*(i+1));i+=1;
    }
    i=0;while i<n{
        let p=copyRegion+24*i;let offset=(300+i*63)*48;
        if read64(p)!=offset || read64(p+8)!=offset || read64(p+16)!=(i+1)*144{finish(244);}
        i+=1;
    }
    if n!=10 || read64(copyRegion+240)!=34567 || read64(copyRegion+248)!=12345{finish(244);}
    if appendSceneRange(0,sceneVertices-3,sceneVertices)!=1 || read64(copyRegion+16)!=144{finish(244);}
    clearRecord(copyRegion,256);copyRegion=old;cursor=prior;
    puts(cs("PASS grouped scene copy offsets, empty spans, final vertex and transfer record bounds\0"));
}

fn testTightPlanes(){
    let old=tightPlanes;let x=eyeX;let y=eyeY;let z=eyeZ;
    eyeX=0.0;eyeY=0.0;eyeZ=0.0;
    let c=sqrt(0.5);
    viewAxes[0]=joint(c,0.0,-c);viewAxes[1]=joint(0.0,1.0,0.0);viewAxes[3]=joint(c,0.0,c);
    prepareCameraPlanes();
    let box=PoseBox{center:joint(4.0,0.0,-0.5),extent:joint(1.0,0.1,0.1)};
    tightPlanes=false;if outsideView(box,false){finish(252);}
    tightPlanes=true;if !outsideView(box,false){finish(252);}
    let jobs=jobCount;let clip=clipSkin;jobCount=1;clipSkin=2;
    posedBoxes[0]=4.0;posedBoxes[1]=0.0;posedBoxes[2]= -0.5;
    posedBoxes[3]=1.0;posedBoxes[4]=0.1;posedBoxes[5]=0.1;
    prepareCameraMask();if !cameraHidden[..][0]{finish(252);}
    posedBoxes[2]=1.0;prepareCameraMask();if cameraHidden[..][0]{finish(252);}
    clipSkin=clip;jobCount=jobs;
    if outsideView(PoseBox{center:joint(4.0,0.0,-0.1),extent:box.extent},false){finish(252);}
    sunAxes[0]=joint(c,c,0.0);sunAxes[1]=joint(-c,c,0.0);sunAxes[2]=joint(0.0,0.0,0.5);
    sunOffsets[0]= -3.0*c;sunOffsets[1]=3.0*c;sunOffsets[2]=0.5;
    prepareLightAxes();
    let corner=PoseBox{center:joint(4.7,0.0,0.0),extent:joint(0.2,0.6,0.1)};
    tightPlanes=false;if outsideView(corner,true){finish(252);}
    tightPlanes=true;if !outsideView(corner,true){finish(252);}
    if outsideView(PoseBox{center:joint(3.2+2.0*c,0.0,0.0),extent:corner.extent},true){finish(252);}
    if outsideView(PoseBox{center:corner.center,extent:joint(-1.0,0.0,0.0)},true){finish(252);}
    var i:i64=0;while i<3{sunOffsets[i]=0.0;i+=1;}
    extraCount=0;tightPlanes=old;eyeX=x;eyeY=y;eyeZ=z;
    puts(cs("PASS rotated camera cancellation, translated solar corners, touching faces and missing bounds\0"));
}
