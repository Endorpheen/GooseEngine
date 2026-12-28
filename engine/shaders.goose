// SPIR-V 1.0 graphics assembler. Constants are collected before the function body.
var words:i64=0;
var codeBase:i64=0;
var serial:i64=64;
var literalCount:i64=0;
var literals:u32[1024];
var post:bool=false;
var settings:i64[32];
const shaderWords:i64=73728;
const shaderIDs:i64=16384;
fn word(v:i64){if words>=shaderWords{finish(71);}put(codeBase+4*words,v);words+=1;}
fn op(n:i64,id:i64){word(n*65536+id);}
// Resource IDs occupy 3000..3199. Literal constants start at 4096.
fn fresh()->i64 {
    serial+=1;if serial==3000{serial=3200;}
    if serial==4096{serial=5120;}if serial>=shaderIDs{finish(71);}
    return serial;
}
fn location(id:i64,slot:i64){op(4,71);word(id);word(30);word(slot);}
fn variable(id:i64,storage:i64){op(4,59);word(5+storage);word(id);word(storage);}
fn load4(id:i64,source:i64){op(4,61);word(4);word(id);word(source);}
fn save4(dest:i64,value:i64){op(3,62);word(dest);word(value);}
fn lit(x:f64)->i64 {
    floatAt(codeBase+4*shaderWords,x);
    let b=mem[..][codeBase/4+shaderWords];
    var i:i64=0;
    while i<literalCount{if literals[..][i]==b{return 4096+i;}i+=1;}
    if i>=1024{finish(71);}
    literals[i]=b;literalCount+=1;return 4096+i;
}
fn binaryOp(ins:i64,a:i64,b:i64)->i64{
    let id=fresh();op(5,ins);word(3);word(id);word(a);word(b);return id;
}
fn plus(a:i64,b:i64)->i64{return binaryOp(129,a,b);}
fn subf(a:i64,b:i64)->i64{return binaryOp(131,a,b);}
fn mulf(a:i64,b:i64)->i64{return binaryOp(133,a,b);}
fn divf(a:i64,b:i64)->i64{return binaryOp(136,a,b);}
fn scale(a:i64,b:f64)->i64{return mulf(a,lit(b));}
fn sq(a:i64)->i64{return mulf(a,a);}
fn ext(ins:i64,a:i64)->i64{
    let id=fresh();op(6,12);word(3);word(id);word(9);word(ins);word(a);return id;
}
fn ext2(ins:i64,a:i64,b:i64)->i64{
    let id=fresh();op(7,12);word(3);word(id);word(9);word(ins);word(a);word(b);return id;
}
fn sat(a:i64)->i64{return ext2(37,lit(1.0),ext2(40,lit(0.0),a));}
fn inv(a:i64)->i64{return subf(lit(1.0),a);}
fn blend(a:i64,b:i64,t:i64)->i64{return plus(a,mulf(subf(b,a),t));}
fn component(vec:i64,k:i64)->i64{
    let id=fresh();op(5,81);word(3);word(id);word(vec);word(k);return id;
}
fn vector(a:i64,b:i64,c:i64,d:i64)->i64{
    let id=fresh();op(7,80);word(4);word(id);word(a);word(b);word(c);word(d);return id;
}
fn branchValue(a:i64,b:i64,test:i64)->i64{
    let id=fresh();op(6,169);word(3);word(id);word(test);word(a);word(b);return id;
}
fn above(a:i64,b:f64)->i64{
    let id=fresh();let v=lit(b);op(5,186);word(17);word(id);word(a);word(v);return id;
}
fn pushRow(index:i64)->i64{
    let id=fresh();op(5,65);word(40);word(id);word(41);word(43+index);
    let result=fresh();load4(result,id);return result;
}
// Depth-only shadow maps have no screen overlay or material inputs.
// The position fetch supplies homogeneous W even for packed ribbon data.
fn casterShader()->i64{
    op(7,15);word(0);word(10);word(0x6e69616d);word(0);word(11);word(14);
    location(11,0);op(4,71);word(14);word(11);word(0);
    op(3,71);word(38);word(2);var i:i64=0;
    while i<4{op(5,72);word(38);word(i);word(35);word(16*i);i+=1;}
    op(2,19);word(1);op(3,33);word(2);word(1);
    op(3,22);word(3);word(32);op(4,23);word(4);word(3);word(4);
    op(4,32);word(6);word(1);word(4);op(4,32);word(8);word(3);word(4);
    variable(11,1);variable(14,3);
    op(6,30);word(38);word(4);word(4);word(4);word(4);
    op(4,32);word(39);word(9);word(38);op(4,32);word(40);word(9);word(4);
    op(4,59);word(39);word(41);word(9);op(4,21);word(42);word(32);word(0);
    i=0;while i<4{op(4,43);word(42);word(43+i);word(i);i+=1;}
    let body=words;op(5,54);word(1);word(10);word(0);word(2);
    op(2,248);word(30);load4(21,11);var clip:i64[4];i=0;
    while i<4{clip[i]=dot4row(pushRow(i),21);i+=1;}
    save4(14,vector(clip[0],clip[1],clip[2],clip[3]));op(1,253);op(1,56);
    return finishModule(body);
}
fn shader(vertex:bool)->i64 {
    let ribbons=!overlayPass && smoothVanes && !post && !firePass && !liquidPass && !depthOnly && !makingDepth && (!plainMaterials || vaneMaterials);
    var extraRail:i64=0;if ribbons{extraRail=1;}
    let rt=!overlayPass && rayMode!=0 && !vertex && !firePass && !post;
    var extra:i64=0;if rayMode>=2 && !post && !vertex{extra=1;}
    if probeGI && rt{extra=1;}
    let heatOut=heatOptics && firePass && !vertex;
    let heatIn=heatOptics && post && !vertex;
    var outputs=extra;if heatOut{outputs+=1;}
    let reflectGas=rt && plumeRays;if reflectGas{outputs+=2;}
    // The extra record after the word buffer holds literal conversion scratch.
    if codeBase==0{codeBase=record(0);cursor+=4*shaderWords;if cursor>recordCapacity{finish(90);}}
    serial=64;words=0;literalCount=0;
    word(0x07230203);if rt{word(66560);}else{word(65536);}word(0);word(shaderIDs);word(0);
    op(2,17);word(1);
    if firePass && !vertex{op(2,17);word(40);}
    if rt{pathCapabilities();}
    op(6,11);word(9);word(0x4c534c47);word(0x6474732e);word(0x3035342e);word(0);
    op(3,14);word(0);word(1);
    if vertex && makingDepth && positionShadows{return casterShader();}
    if vertex {op(12+extraRail,15);word(0);} else if rt{if shadowed(){op(17+outputs+extraRail,15);}else{op(13+outputs+extraRail,15);}word(4);}else {op(9+outputs+extraRail,15);word(4);}
    word(10);word(0x6e69616d);word(0);word(11);word(12);word(13);word(18);
    if ribbons{word(19);}
    if rt {word(3151);word(41);word(60);word(3003);if shadowed(){word(55);word(3161);word(3162);word(3174);}}
    if probeGI && rt{word(3103);extra=0;}else if extra==1{word(3100);}
    if heatOut{word(3191);}
    if reflectGas{word(3194);word(3188);}
    if vertex {word(14);word(15);word(16);} else {op(3,16);word(10);word(7);}
    if !vertex && !post && (!firePass || earlyVolumes){op(3,16);word(10);word(9);}
    location(11,0);location(12,1);location(18,2);
    if ribbons{location(19,3);}
    if firePass{op(3,71);if vertex{word(15);}else{word(11);}word(14);}
    if firePass && !vertex{
        op(4,71);word(3182);word(34);word(depthSetIndex());
        op(4,71);word(3182);word(33);word(0);
        op(4,71);word(3182);word(43);word(0);
        op(4,71);word(3188);word(34);word(depthSetIndex());
        op(4,71);word(3188);word(33);word(1);
    }
    if vertex {
        location(13,2);op(4,71);word(14);word(11);word(0);
        location(15,0);location(16,1);
    } else {location(13,0);}
    op(3,71);word(38);word(2);
    var j:i64=0;
    while j<8 {op(5,72);word(38);word(j);word(35);word(16*j);j+=1;}
    if (post || shadowed()) && !vertex{
        op(4,71);word(55);word(34);word(0);
        op(4,71);word(55);word(33);word(0);
        if !post{
            op(4,71);word(3161);word(34);word(0);op(4,71);word(3161);word(33);word(1);
            op(4,71);word(3162);word(34);word(0);op(4,71);word(3162);word(33);word(2);
        }
    }
    if !vertex && !post && shadowed(){projectorDecoration();}
    if rt{pathDecorations();op(4,71);word(3151);word(11);word(23);}
    if reflectGas{
        op(4,71);word(3194);word(34);word(traceSetIndex());op(4,71);word(3194);word(33);word(3);
        op(3,71);word(3194);word(24);
        op(4,71);word(3188);word(34);word(traceSetIndex());op(4,71);word(3188);word(33);word(4);
    }
    if extra==1{location(3100,1);}
    if heatOut{location(3191,1+extra);}
    if heatIn{op(4,71);word(3192);word(34);word(0);op(4,71);word(3192);word(33);word(2);}
    if rayMode>=2 && post && !vertex{op(4,71);word(3101);word(34);word(0);op(4,71);word(3101);word(33);word(1);}
    op(2,19);word(1);op(3,33);word(2);word(1);
    op(3,22);word(3);word(32);op(4,23);word(4);word(3);word(4);
    op(4,32);word(6);word(1);word(4);op(4,32);word(8);word(3);word(4);
    op(2,20);word(17);
    variable(11,1);variable(12,1);
    if ribbons{if vertex{variable(19,3);}else{variable(19,1);}}
    if vertex {variable(13,1);variable(14,3);variable(15,3);variable(16,3);variable(18,3);}
    else {variable(13,3);variable(18,1);}
    op(10,30);word(38);j=0;while j<8{word(4);j+=1;}
    op(4,32);word(39);word(9);word(38);op(4,32);word(40);word(9);word(4);
    op(4,59);word(39);word(41);word(9);
    op(4,21);word(42);word(32);word(0);
    j=0;while j<8{op(4,43);word(42);word(43+j);word(j);j+=1;}
    if firePass && !vertex{
        op(9,25);word(3180);word(3);word(6);word(0);word(0);word(0);word(2);word(0);
        op(4,32);word(3181);word(0);word(3180);op(4,59);word(3181);word(3182);word(0);
        op(4,23);word(3183);word(42);word(2);
        op(5,44);word(3183);word(3184);word(43);word(43);
    }
    if (firePass && !vertex) || reflectGas{
        op(9,25);word(3185);word(3);word(2);word(0);word(0);word(0);word(1);word(0);
        op(3,27);word(3186);word(3185);
        op(4,32);word(3187);word(0);word(3186);op(4,59);word(3187);word(3188);word(0);
        if !reflectGas{op(4,23);word(3189);word(3);word(3);}
    }
    if (post || shadowed()) && !vertex{
        op(4,23);word(51);word(3);word(2);
        op(9,25);word(52);word(3);word(1);if post{word(0);}else{word(1);}word(0);word(0);word(1);word(0);
        op(3,27);word(53);word(52);op(4,32);word(54);word(0);word(53);
        op(4,59);word(54);word(55);word(0);
        if !post{op(4,59);word(54);word(3161);word(0);op(4,59);word(54);word(3162);word(0);}
    }
    if !vertex && !post && shadowed(){projectorTypes();}
    if rt{pathTypes();op(4,32);word(3150);word(1);word(17);op(4,59);word(3150);word(3151);word(1);}
    if reflectGas{op(4,59);word(3002);word(3194);word(12);}
    if extra==1{variable(3100,3);}
    if heatOut{variable(3191,3);}
    if heatIn{op(4,59);word(54);word(3192);word(0);}
    if rayMode>=2 && post && !vertex{op(4,59);word(54);word(3101);word(0);}
    let body=words;
    op(5,54);word(1);word(10);word(0);word(2);
    op(2,248);word(30);
    if rt{op(4,59);word(62);word(63);word(7);op(4,61);word(58);word(3010);word(60);}
    load4(21,11);load4(22,12);
    if vertex {
        load4(23,13);
        let mode=component(23,3);
        let screen=above(mode,9.5);
        var vertexPos:i64=21;var attrib:i64=23;
        if smoothVanes && !post && !firePass && !liquidPass{
            let code=scale(component(21,3),-1.0);let rail=above(code,1.5);
            vertexPos=vector(component(21,0),component(21,1),component(21,2),branchValue(lit(1.0),component(21,3),rail));
            if ribbons{
                let slotID=ext(8,scale(code,0.5));
                let ordinate=subf(code,scale(slotID,2.0));let loft=above(code,15.0);
                let u=branchValue(subf(scale(subf(slotID,lit(8.0)),1.0/2048.0),lit(1.0)),scale(subf(slotID,lit(2.0)),18.0),loft);
                let v=branchValue(subf(ordinate,lit(1.0)),scale(ordinate,18.0),loft);
                let a=component(23,0);let b=component(23,1);
                attrib=vector(branchValue(u,a,rail),branchValue(v,b,rail),component(23,2),mode);
                save4(19,vector(a,b,component(22,3),branchValue(lit(1.0),lit(0.0),rail)));
            }
        }
        var coords:i64[4];j=0;
        while j<4{
            let row=pushRow(j);
            let d=fresh();op(5,148);word(3);word(d);word(row);word(vertexPos);
            coords[j]=branchValue(component(21,j),d,screen);j+=1;
        }
        let hand=above(ext(4,plus(mode,lit(2.0))),0.4);
        let zWorld=plus(scale(coords[2],0.84),scale(coords[3],0.16));
        let zHand=plus(scale(coords[2],0.12),scale(coords[3],0.015));
        if !makingDepth{coords[2]=branchValue(coords[2],branchValue(zWorld,zHand,hand),screen);}
        let pos=vector(coords[0],coords[1],coords[2],coords[3]);
        save4(14,pos);save4(15,22);save4(16,attrib);save4(18,vertexPos);
    } else {
        load4(23,18);
        if ribbons{load4(20,19);}
        if post {save4(13,postColor());}else if liquidPass{save4(13,liquidColor());if extra==1{save4(3100,vector(indirectWater.x,indirectWater.y,indirectWater.z,waterAlpha));}}else if firePass{
            if heatOut{save4(3191,vector(lit(0.0),lit(0.0),lit(0.0),lit(0.0)));}
            if shutterTrails{exposureBranch(extra);}
            crystalBranch(extra);
            loadVolumeLimit();
            beamBranch(extra);
            let volume=fireColor();save4(13,volume);
            // Composite the same transmittance over indirect radiance, retaining the normal guide.
            if extra==1{save4(3100,vector(lit(0.0),lit(0.0),lit(0.0),component(volume,3)));}
        }else if overlayPass{
            save4(13,vector(component(21,0),component(21,1),component(21,2),lit(0.0)));
            if extra==1{
                var marker=lit(4.0);if receiverFilter{marker=lit(-16.0);}
                save4(3100,vector(lit(0.0),lit(0.0),lit(0.0),marker));
            }
        }else{save4(13,shade());}
    }
    op(1,253);op(1,56);
    return finishModule(body);
}
// Reserve space for the actual literal table only. Move the body back
// to front because its source and destination normally overlap.
fn shaderFits(end:i64,count:i64)->bool{
    return end>=0 && end<=shaderWords && count>=0 && count<=literals.len && count<=(shaderWords-end)/4;
}
fn packConstants(body:i64){
    let end=words;let count=literalCount;let shift=4*count;
    if body<0 || body>end || !shaderFits(end,count){finish(71);}
    if shift==0{return;}
    let first=codeBase/4;var k=end;
    while k>body{k-=1;mem[first+k+shift]=mem[..][first+k];}
    words=body;var j:i64=0;
    while j<count{op(4,43);word(3);word(4096+j);word(literals[..][j] as i64);j+=1;}
    words=end+shift;
}
fn finishModule(body:i64)->i64{
    packConstants(body);
    if words>60000{logNum("Packed shader words %ld\0",words);logNum(" free %ld\n\0",shaderWords-words);}
    let info=record(16);wide(info+24,words*4);linkAt(info+32,codeBase);
    let out=record(0);
    check(vkCreateShaderModule(device,addr(info),0,addr(out)));
    return read64(out);
}
