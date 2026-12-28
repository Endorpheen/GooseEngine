// Scalar graph for material evaluation. Components are SPIR-V result IDs.
struct Ray {x:i64,y:i64,z:i64}
fn dp(a:Ray,b:Ray)->i64{return plus(plus(mulf(a.x,b.x),mulf(a.y,b.y)),mulf(a.z,b.z));}
fn norm(a:Ray)->Ray{
    let f=ext(32,plus(dp(a,a),lit(0.00000001)));
    return Ray{x:mulf(f,a.x),y:mulf(f,a.y),z:mulf(f,a.z)};
}
// Cross products scale with triangle area. Clamp the denominator only
// at degeneracy so small and large facets have the same unit normal.
fn facetNormal(a:Ray,b:Ray)->Ray{
    let c=cross3(a,b);
    if !contactSegments{return norm(c);}
    return times3(c,ext(32,ext2(40,lit(0.000000000000000000000001),dp(c,c))));
}
fn sum3(a:Ray,b:Ray)->Ray{return Ray{x:plus(a.x,b.x),y:plus(a.y,b.y),z:plus(a.z,b.z)};}
fn deriv(a:i64,ins:i64)->i64{let id=fresh();op(4,ins);word(3);word(id);word(a);return id;}
fn cross3(a:Ray,b:Ray)->Ray{
    return Ray{x:subf(mulf(a.y,b.z),mulf(a.z,b.y)),y:subf(mulf(a.z,b.x),mulf(a.x,b.z)),z:subf(mulf(a.x,b.y),mulf(a.y,b.x))};
}
fn hash2(x:i64,y:i64)->i64{return ext(10,scale(ext(13,plus(scale(x,13.153),scale(y,77.827))),4375.539));}
fn ease(x:i64)->i64{return mulf(sq(x),subf(lit(3.0),scale(x,2.0)));}
fn field(x:i64,y:i64)->i64{
    let i=ext(8,x);let j=ext(8,y);let u=ease(ext(10,x));let v=ease(ext(10,y));
    let p=plus(i,lit(1.0));let q=plus(j,lit(1.0));
    return blend(blend(hash2(i,j),hash2(p,j),u),blend(hash2(i,q),hash2(p,q),u),v);
}
fn falloff(a:i64)->i64{return divf(lit(1.0),plus(lit(1.0),a));}
fn outdoorExtinction(y:i64,observerY:i64)->i64{
    let lowMist=ext(27,scale(ext2(40,lit(0.0),plus(y,observerY)),-0.096));
    return plus(lit(0.009),scale(lowMist,0.013));
}
fn airThroughput(distance:i64,densityAir:i64,snow:i64,rain:i64)->i64{
    return ext(27,mulf(distance,subf(scale(densityAir,-1.0),plus(scale(snow,0.016),scale(rain,0.004)))));
}
// Bend two scales of longitudinal grain around the full cross-section.
// Evaluate the footprint before the material branch, including at silhouettes.
fn woodRelief(x:i64,y:i64,z:i64,wear:i64,active:i64)->Ray{
    let span=plus(plus(ext(4,deriv(x,207)),ext(4,deriv(z,207))),plus(ext(4,deriv(x,208)),ext(4,deriv(z,208))));
    let neutral=gray(lit(0.0));let end=fresh();let skip=fresh();pathBranch(active,end,skip);
    let warp=field(plus(scale(x,4.7),scale(z,3.8)),scale(y,1.64));
    let a=plus(scale(x,9.3),plus(scale(warp,0.86),scale(y,0.49)));
    let b=plus(scale(z,9.3),subf(scale(y,0.62),scale(warp,0.74)));
    let plates=field(a,b);
    let fine=field(plus(scale(a,3.48),scale(y,1.6)),subf(scale(b,3.48),scale(y,1.3)));
    let resolved=falloff(sq(scale(span,54.0)));
    let fibers=blend(lit(0.5),fine,resolved);
    let seam=falloff(scale(sq(subf(plus(plates,scale(fibers,0.19)),lit(0.58))),238.0));
    let split=mulf(resolved,falloff(scale(sq(subf(fine,lit(0.54))),572.0)));
    let ridge=subf(plus(scale(plates,0.63),scale(fibers,0.37)),plus(scale(seam,0.71),scale(split,0.26)));
    let height=plus(scale(ridge,0.014),scale(wear,0.0024));
    let tint=plus(lit(0.58),plus(scale(ridge,0.64),scale(wear,0.31)));
    return pathMerge(Ray{x:height,y:tint,z:warp},neutral,end,skip);
}
fn turnedNormal(mode:i64,fallback:Ray)->Ray{
    let active=above(inv(scale(ext(4,plus(mode,lit(2.225))),7.0)),0.0);
    let end=fresh();let skip=fresh();pathBranch(active,end,skip);
    let angle=scale(plus(mode,lit(2.12)),-31.25);
    let x=ext(14,angle);let y=ext(13,angle);
    // Apply the inverse transpose of the local Z shear in point().
    let z=plus(component(21,3),subf(scale(x,0.16),scale(y,0.074)));
    let right=norm(unpackRay(pushRow(0)));let down=norm(unpackRay(pushRow(1)));
    let forward=unpackRay(pushRow(3));
    let value=norm(sum3(diff3(times3(right,x),times3(down,y)),times3(forward,z)));
    return pathMerge(value,fallback,end,skip);
}
var earlyTransport:bool=false;
fn shade()->i64{
    let param=pushRow(4);let lamp=pushRow(5);let bolt=pushRow(6);
    let t=component(param,3);
    let x=component(23,0);let y=component(23,1);let z=component(23,2);
    let eye=Ray{x:subf(component(param,0),x),y:subf(component(param,1),y),z:subf(component(param,2),z)};
    let view=norm(eye);let distance=ext(31,dp(eye,eye));
    if inspectPass==24 || inspectPass==25{
        if rayMode>=2{save4(3100,vector(lit(0.0),lit(0.0),lit(0.0),lit(-16.0)));}
        return vector(component(21,0),component(21,1),component(21,2),distance);
    }
    if inspectPass==22 && rayMode>=2{
        // This diagnostic supplies known radiance and an explicit signed guide.
        save4(3100,vector(component(21,0),component(21,1),component(21,2),component(22,2)));
        return vector(lit(0.0),lit(0.0),lit(0.0),distance);
    }
    // Certified opaque rigs have just three tags. Preserve the actual tag
    // for smooth normals and vane response. All other tests see ordinary material.
    let tag=component(22,3);let grainID=component(22,2);
    var mode=tag;if vaneMaterials{mode=lit(0.0);}
    var skin=above(lit(0.0),0.5);var scutes=skin;
    if !plainMaterials{
        skin=above(scale(grainID,-1.0),0.51);
        scutes=above(scale(grainID,-1.0),0.84);
    }
    let amount=branchValue(lit(0.112),grainID,skin);
    var bark=above(inv(scale(ext(4,plus(grainID,lit(0.28))),24.0)),0.5);
    if vaneMaterials || rigidMaterials{bark=above(lit(0.0),0.5);}
    var leaf=above(inv(scale(ext(4,subf(mode,lit(0.81))),28.0)),0.5);
    if rigidMaterials{leaf=above(lit(0.0),0.5);}
    let bindU=scale(subf(mode,branchValue(lit(-1.0),lit(0.0),above(scale(mode,-1.0),0.5))),6.25);
    let bindV=scale(plus(grainID,lit(1.17)),10.752688);
    let hand=above(inv(ext(4,plus(mode,lit(2.0)))),0.6);
    let anchored=above(inv(scale(ext(4,subf(mode,lit(0.086))),33.0)),0.0);
    let carved=above(inv(scale(ext(4,subf(mode,lit(0.171))),3500.0)),0.0);
    let localCoordinates=above(branchValue(lit(1.0),branchValue(lit(1.0),lit(0.0),anchored),carved),0.5);
    var worldU=branchValue(component(22,0),branchValue(component(22,0),plus(x,scale(z,0.719)),hand),localCoordinates);
    var worldV=branchValue(component(22,1),branchValue(component(22,1),plus(y,scale(z,0.933)),hand),localCoordinates);
    var stemMask=above(lit(0.0),0.5);var turn=lit(0.0);var axial=lit(0.0);
    if barkCoordinates && !vaneMaterials && !rigidMaterials{
        stemMask=above(branchValue(scale(tag,-1.0),lit(0.0),bark),1.04);
        turn=scale(subf(tag,lit(barkTagMin)),1.0/(barkTagMax-barkTagMin));
        axial=scale(subf(grainID,lit(barkHeightBase)),384.0);
        worldU=branchValue(ext(13,scale(turn,6.283185307)),worldU,stemMask);
        worldV=branchValue(axial,worldV,stemMask);
    }
    var underfur=above(lit(0.0),0.5);
    if !plainMaterials{underfur=above(inv(scale(ext(4,plus(grainID,lit(0.748))),12.7)),0.0);}
    let u=branchValue(scale(plus(mode,lit(1.0)),15.384615),branchValue(bindU,worldU,scutes),underfur);
    let v=branchValue(scale(plus(grainID,lit(0.76)),111.111111),branchValue(bindV,worldV,scutes),underfur);
    let tex=field(scale(u,3.8),scale(v,3.8));
    let frequency=branchValue(lit(481.0),lit(37.0),skin);
    let grainA=field(mulf(u,frequency),mulf(v,frequency));
    let fibersFine=coatGrain(u,v,tex,underfur);
    var wear=grainA;
    if settings[3]>0{wear=blend(grainA,field(scale(u,111.0),scale(v,111.0)),lit(0.48));}
    // Directional grain, cracked oxide and a distance-filtered scratch mask.
    let ridges=field(plus(scale(u,36.0),scale(tex,1.12)),scale(v,215.0));
    let detailFade=inv(sat(scale(subf(distance,lit(3.0)),0.067)));
    let scratch=mulf(sat(scale(subf(ridges,lit(0.724)),6.9)),detailFade);
    let oxide=sat(scale(subf(plus(tex,scale(wear,0.36)),lit(0.77)),4.25));
    let pattern=plus(scale(tex,0.51),plus(scale(wear,0.41),scale(ridges,0.08)));
    let dx=Ray{x:deriv(x,207),y:deriv(y,207),z:deriv(z,207)};
    let dy=Ray{x:deriv(x,208),y:deriv(y,208),z:deriv(z,208)};
    let faceN=facetNormal(dx,dy);
    let curvedFace=above(ext(4,plus(tag,lit(1.0))),0.4);
    var n=norm(Ray{x:branchValue(faceN.x,component(22,0),curvedFace),y:branchValue(faceN.y,component(22,1),curvedFace),z:branchValue(faceN.z,component(21,3),curvedFace)});
    if !plainMaterials{n=turnedNormal(mode,n);}
    if smoothVanes && (!plainMaterials || vaneMaterials){n=chooseRay(above(component(20,3),0.5),norm(unpackRay(20)),n);}
    let sign=ext(6,dp(n,view));
    let bump=branchValue(lit(0.158),branchValue(plus(lit(0.039),scale(scratch,0.043)),scale(amount,0.41),hand),bark);
    // Recover a tangent-plane height gradient in world units. Limit slopes at silhouettes.
    let pits=sat(scale(subf(lit(0.32),wear),5.4));
    let metalRelief=subf(scale(grainA,0.00087),plus(scale(pits,0.00121),scale(scratch,0.00143)));
    let wrinkle=falloff(scale(sq(ext(13,plus(scale(v,322.0),scale(tex,8.0)))),29.0));
    let skinRelief=subf(scale(grainA,0.00029),scale(wrinkle,0.00018));
    var scales=lit(0.0);if !plainMaterials{scales=plates(u,v,tex);}
    let plainBark=above(branchValue(lit(0.0),branchValue(lit(1.0),lit(0.0),bark),stemMask),0.5);
    var cambium=gray(lit(0.0));if !rigidMaterials{cambium=woodRelief(x,y,z,wear,plainBark);}
    if barkCoordinates && !vaneMaterials && !rigidMaterials{
        let across=plus(ext(4,deriv(turn,207)),ext(4,deriv(turn,208)));
        let along=plus(ext(4,deriv(axial,207)),ext(4,deriv(axial,208)));
        let pitchSize=plus(scale(across,3.2),scale(along,0.21));
        let end=fresh();let pass=fresh();pathBranch(stemMask,end,pass);
        cambium=pathMerge(barkLayers(turn,axial,pitchSize),cambium,end,pass);
    }
    let barkHeight=cambium.x;
    let lichenMask=branchValue(cambium.z,lit(0.0),stemMask);
    let dermis=branchValue(plus(scale(scales,0.0031),skinRelief),branchValue(scale(fibersFine,0.00087),skinRelief,underfur),scutes);
    var terrainTag=above(inv(scale(ext(4,subf(mode,lit(0.245))),92.0)),0.5);
    var bedTint=gray(lit(1.0));
    if rigidMaterials{terrainTag=above(lit(0.0),0.5);}else{bedTint=forestBed(x,z,terrainTag);}
    let gravel=plus(scale(bedTint.y,0.016),scale(wear,0.004));
    let otherRelief=branchValue(dermis,branchValue(barkHeight,branchValue(gravel,metalRelief,terrainTag),bark),skin);
    let fissure=mulf(sat(scale(subf(wear,lit(0.42)),4.6)),falloff(scale(sq(subf(plus(tex,scale(grainA,0.072)),lit(0.539))),12341.0)));
    let fluting=ext(13,plus(scale(u,331.0),plus(scale(tex,2.81),scale(ext(13,scale(v,3.76)),1.44))));
    var relief=branchValue(plus(otherRelief,subf(branchValue(scale(fluting,0.00085),lit(0.0),carved),scale(fissure,0.0026))),otherRelief,localCoordinates);
    let tx=cross3(dy,faceN);let ty=cross3(faceN,dx);
    // Project the comb onto the smooth normal to keep highlights continuous
    // across the facets of a skinned coat. The rest field perturbs the lay.
    let comb=Ray{x:scale(subf(tex,lit(0.5)),0.34),y:lit(-1.0),z:lit(0.21)};
    let hairAxis=norm(diff3(comb,times3(n,dp(comb,n))));
    let soil=terrainTag;
    let wetAmount=branchValue(sat(component(22,0)),lit(0.0),soil);
    let frozen=mulf(wetAmount,sat(component(22,1)));
    var wetFilm=above(inv(scale(ext(4,plus(grainID,lit(0.431))),41.0)),0.3);
    if rigidMaterials{wetFilm=above(lit(0.0),0.5);}
    var surfaceRGB=unpackRay(21);var cornea=above(lit(0.0),0.5);
    if !plainMaterials && continuousEyes && !omitIris{
        cornea=above(branchValue(inv(scale(ext(4,plus(tag,lit(1.32))),16.0)),lit(0.0),wetFilm),0.0);
        surfaceRGB=irisPigment(tag,grainID,cornea);
    }
    var metal=sat(mulf(sat(scale(subf(amount,lit(0.2)),10.0)),subf(plus(lit(0.54),scale(tex,0.47)),scale(oxide,0.36))));
    let roughDry=ext2(40,lit(0.16),subf(plus(lit(0.183),plus(plus(scale(pattern,0.31),scale(mulf(pits,detailFade),0.116)),scale(inv(metal),0.29))),scale(scratch,0.029)));
    let texU=scale(component(22,0),0.05555556);let texV=scale(component(22,1),0.05555556);
    let veins=leafTissue(texU,texV);
    var feather=above(lit(0.0),0.5);var barbs=lit(0.0);var plume=lit(0.0);
    var reliefGain=sat(scale(bump,8.0));var barbDir=gray(lit(0.0));var spine=lit(0.0);var grooveX=lit(0.0);var grooveY=lit(0.0);
    var shaftDir=gray(lit(0.0));var vaneRough=roughDry;
    if !plainMaterials || vaneMaterials{
        let featherU=ext(4,texU);
        feather=above(inv(scale(ext(4,subf(tag,lit(1.0))),64.0)),0.5);
        // UV isolines rotate with the deformed vane. Differentiate before
        // helper lanes exit, including when a quad crosses the shaft.
        let along=diff3(times3(dy,deriv(texU,207)),times3(dx,deriv(texU,208)));
        shaftDir=norm(times3(along,lit(100000.0)));
        let footprint=plus(ext(4,deriv(texU,207)),ext(4,deriv(texU,208)));
        let radius=plus(lit(0.012),scale(inv(sat(texV)),0.039));
        let width=plus(radius,scale(footprint,0.44));
        let shaft=mulf(divf(radius,width),falloff(sq(divf(featherU,width))));
        if fiberBundles{
            let sample=barbResponse(texU,texV,amount,shaft,feather);
            let response=sample.response;barbs=response.x;plume=response.y;vaneRough=response.z;
            if vaneRelief{
                // Both height and the sheen direction follow the posed surface.
                let heightV=scale(shaft,0.0024);
                relief=branchValue(heightV,relief,feather);
                reliefGain=branchValue(lit(1.0),reliefGain,feather);
                metal=branchValue(lit(0.0),metal,feather);
                let sx=sample.dx;let sy=sample.dy;
                let across=diff3(times3(dy,sx),times3(dx,sy));
                let gradient=branchValue(sample.slope,lit(0.0),feather);
                grooveX=mulf(sx,gradient);grooveY=mulf(sy,gradient);
                barbDir=norm(times3(across,lit(100000.0)));spine=shaft;
            }
        }else{
            let sweep=plus(scale(featherU,32.0),plus(scale(texU,4.7),scale(sq(featherU),12.8)));
            let arc=subf(mulf(texV,plus(lit(369.0),scale(amount,379.0))),sweep);
            let featherArc=plus(arc,scale(ext(13,plus(scale(arc,0.237),scale(texU,1.87))),1.48));
            let bandwidth=plus(ext(4,deriv(featherArc,207)),ext(4,deriv(featherArc,208)));
            let featherFilter=inv(sat(scale(subf(bandwidth,lit(1.03)),0.43)));
            barbs=mulf(featherFilter,ext(13,featherArc));
            let down=mulf(inv(sat(scale(bandwidth,0.083))),ext(13,scale(featherArc,0.247)));
            plume=plus(plus(plus(lit(0.96),scale(barbs,0.152)),scale(shaft,0.18)),scale(down,0.083));
            vaneRough=subf(plus(lit(0.76),scale(down,0.042)),scale(shaft,0.18));
        }
    }
    var heightX=deriv(relief,207);var heightY=deriv(relief,208);
    if vaneRelief && (!plainMaterials || vaneMaterials){
        heightX=plus(heightX,grooveX);heightY=plus(heightY,grooveY);
    }
    let slope=sum3(times3(tx,heightX),times3(ty,heightY));
    let area=ext2(40,lit(0.000000001),dp(dx,tx));
    let limit=ext(32,plus(sq(area),scale(dp(slope,slope),10.0)));
    let reliefWeight=mulf(mulf(detailFade,reliefGain),limit);
    let normal=norm(diff3(times3(n,sign),times3(slope,reliefWeight)));
    let featherMask=branchValue(lit(1.0),lit(0.0),feather);
    let baseTex=plus(subf(lit(0.74),scale(mulf(mulf(pits,metal),detailFade),0.122)),mulf(amount,scale(subf(pattern,lit(0.5)),2.75)));
    let wood=above(inv(scale(ext(4,subf(mode,lit(0.17))),15.0)),0.5);
    let cloth=above(inv(scale(ext(4,subf(mode,lit(0.34))),15.0)),0.5);
    let growth=plus(scale(v,112.0),plus(scale(tex,2.3),scale(ext(13,scale(u,2.7)),3.2)));
    let ring=plus(lit(0.83),plus(scale(ext(13,growth),0.096),scale(ext(13,scale(growth,2.7)),0.039)));
    var clothFill=lit(1.0);var woven=above(lit(0.0),0.5);
    var weave=plus(lit(0.87),scale(mulf(ext(13,scale(x,438.0)),ext(13,scale(plus(y,z),397.0))),0.074));
    if smoothVanes && !plainMaterials{
        woven=above(branchValue(component(20,3),lit(0.0),cloth),0.5);
        let cavity=sat(scale(subf(mode,lit(0.34)),1.0/0.018));
        clothFill=branchValue(inv(scale(cavity,0.87)),clothFill,woven);
        let warp=scale(component(22,0),604.0);let weft=scale(component(22,1),1380.0);
        let span=ext2(40,plus(ext(4,deriv(warp,207)),ext(4,deriv(warp,208))),plus(ext(4,deriv(weft,207)),ext(4,deriv(weft,208))));
        let thread=mulf(ext(13,warp),ext(13,weft));
        let clothTone=plus(lit(0.87),scale(mulf(thread,inv(sat(scale(span,0.31831)))),0.083));
        weave=branchValue(clothTone,weave,woven);
    }
    let ordinary=branchValue(mulf(ring,baseTex),branchValue(weave,branchValue(plume,baseTex,above(tag,0.5)),cloth),wood);
    let tile=above(inv(scale(ext(4,subf(mode,lit(0.46))),41.0)),0.5);
    let roughSurface=branchValue(plus(lit(0.135),scale(wear,0.12)),branchValue(vaneRough,roughDry,feather),tile);
    let dryRough=branchValue(lit(0.102),branchValue(plus(lit(0.54),scale(scales,-0.23)),roughSurface,scutes),wetFilm);
    var moisture=lit(0.0);if shadowed(){moisture=component(lightRow(43),2);}
    let barkRough=plus(lit(0.744),plus(scale(wear,0.121),scale(lichenMask,0.063)));
    let dryFilm=branchValue(lit(0.87),branchValue(barkRough,dryRough,stemMask),woven);
    let wetRough=ext2(40,lit(0.12),subf(dryFilm,scale(moisture,0.19)));
    let rough=blend(wetRough,plus(lit(0.081),scale(mulf(frozen,wear),0.156)),wetAmount);
    let cellU=scale(texU,2.0);let cellV=scale(texV,2.0);
    let seam=ext2(37,ext(10,cellU),ext(10,cellV));
    let pixelSpan=plus(plus(ext(4,deriv(cellU,207)),ext(4,deriv(cellU,208))),plus(ext(4,deriv(cellV,207)),ext(4,deriv(cellV,208))));
    // Helper lanes participate in every screen derivative before exiting.
    if rayMode!=0{
        let helper=fresh();let done=fresh();let active=fresh();
        op(4,61);word(17);word(helper);word(3151);
        op(3,247);word(active);word(0);op(4,250);word(helper);word(done);word(active);
        op(2,248);word(done);op(1,253);op(2,248);word(active);
    }
    let enamel=blend(plus(lit(0.39),scale(sat(scale(seam,47.0)),0.62)),lit(0.994),sat(scale(pixelSpan,9.0)));
    let coated=branchValue(mulf(enamel,plus(lit(0.92),scale(wear,0.087))),ordinary,tile);
    let tinted=branchValue(plus(lit(0.924),subf(scale(grainA,0.088),scale(wrinkle,0.051))),coated,skin);
    let pigment=plus(lit(0.41),plus(scale(scales,0.53),scale(tex,0.27)));
    let pigmentBase=branchValue(pigment,branchValue(plus(lit(0.82),scale(wear,0.19)),tinted,leaf),scutes);
    let carving=mulf(pigmentBase,plus(inv(scale(fissure,0.46)),branchValue(scale(fluting,0.071),lit(0.0),carved)));
    let coating=branchValue(plus(plus(lit(0.843),scale(tex,0.183)),scale(fibersFine,0.271)),branchValue(carving,pigmentBase,localCoordinates),underfur);
    let barkTint=cambium.y;
    let albedo=branchValue(lit(1.0),branchValue(barkTint,coating,bark),cornea);
    // Keep direct BRDF intermediates out of the nested ray-query region.
    // Secondary projector hits need the shadow descriptors in either order.
    let position=Ray{x:x,y:y,z:z};
    var glassRoof=above(lit(0.0),0.5);var vault=gray(lit(0.0));
    if !rigidMaterials{
        glassRoof=above(scale(mode,-1.0),3.12);
        let skyEnd=fresh();let skySkip=fresh();pathBranch(glassRoof,skyEnd,skySkip);
        var sight=norm(diff3(times3(view,lit(-1.0)),times3(normal,lit(0.017))));
        if paneOptics{sight=times3(view,lit(-1.0));}
        vault=pathMerge(celestialDome(sight,t),gray(lit(0.0)),skyEnd,skySkip);
    }
    var indirect=gray(lit(0.0));
    if earlyTransport{
        if shadowed(){loadShadowMaps();}
        indirect=transport(position,normal,faceN,view,rough,mode,metal,unpackRay(lamp),vault);
    }
    let l=Ray{x:subf(component(lamp,0),x),y:subf(component(lamp,1),y),z:subf(component(lamp,2),z)};
    let s=Ray{x:subf(component(bolt,0),x),y:subf(component(bolt,1),y),z:subf(component(bolt,2),z)};
    let light=norm(l);let h=norm(sum3(view,light));
    let nl=sat(dp(normal,light));let nv=sat(dp(normal,view));let nh=sat(dp(normal,h));
    let a2=sq(sq(rough));
    let distribution=divf(a2,plus(lit(0.0001),scale(sq(plus(mulf(sq(nh),subf(a2,lit(1.0))),lit(1.0))),3.14159)));
    let vis=smithVisibility(nv,nl,a2);
    let fresnel=ext2(26,inv(sat(dp(view,h))),lit(5.0));
    let hot=above(ext2(40,component(21,0),component(21,2)),1.43);
    let litPanel=radianceSurface(mode);
    var ui=above(mode,9.5);var river=above(mode,1.5);
    var skyPixel=above(scale(mode,-1.0),3.29);
    var transmitted=above(scale(mode,-1.0),2.5);
    if rigidMaterials{let disabled=above(lit(0.0),0.5);ui=disabled;river=disabled;skyPixel=disabled;transmitted=disabled;}
    // Exclude only materials whose final RGB entirely replaces the lit
    // surface. Foliage still consumes the directional visibility term.
    var receiveLight=branchValue(lit(0.0),lit(1.0),skyPixel);
    receiveLight=branchValue(lit(0.0),receiveLight,hot);
    receiveLight=branchValue(lit(0.0),receiveLight,river);
    receiveLight=branchValue(lit(0.0),receiveLight,litPanel);
    if paneOptics && prunePaneLight{receiveLight=branchValue(lit(0.0),receiveLight,transmitted);}
    var rtVisibility=gray(lit(1.0));
    if rayMode!=0{
        // These final material selections replace the entire local lamp term.
        // Keep the visibility diagnostic independent of the material response.
        let demand=branchValue(lit(0.0),mulf(nl,receiveLight),leaf);
        var castNormal=normal;
        if contactSegments{
            castNormal=times3(faceN,ext(6,dp(faceN,view)));
        }
        rtVisibility=localVisibility(position,castNormal,l,false,demand,true);
    }
    var areaFill=gray(lit(0.0));
    if areaPass{
        let facing=times3(faceN,ext(6,dp(faceN,view)));
        areaFill=areaIrradiance(position,normal,facing,receiveLight);
    }
    if inspectPass==23{
        if rayMode>=2{save4(3100,vector(lit(0.0),lit(0.0),lit(0.0),lit(-16.0)));}
        return packRay(areaFill);
    }
    let lampDistance=ext2(40,lit(0.75),dp(l,l));
    let lampIntensity=divf(component(lamp,3),lampDistance);
    let indoor=above(scale(component(bolt,3),-1.0),0.5);let daylight=above(scale(component(bolt,3),-1.0),1.5);
    let arc=mulf(ext2(40,lit(0.0),component(bolt,3)),falloff(scale(dp(s,s),0.9)));
    let lava=falloff(plus(scale(sq(subf(ext(4,x),lit(3.55))),1.7),scale(sq(y),0.55)));
    let roomSun=roomDirection();
    let sun=Ray{x:branchValue(lit(roomSun.x),lit(-0.49),indoor),y:branchValue(lit(roomSun.y),lit(0.75),indoor),z:branchValue(lit(roomSun.z),lit(-0.43),indoor)};
    let key=sat(dp(normal,sun));
    let keyHalf=norm(sum3(view,sun));
    let fiberLobe=coatSheen(hairAxis,view,sun,nv);
    let keyDenom=plus(mulf(sq(sat(dp(normal,keyHalf))),subf(a2,lit(1.0))),lit(1.0));
    let keySpec=mulf(smithVisibility(nv,key,a2),divf(a2,plus(lit(0.00005),scale(sq(keyDenom),3.14159))));
    let keyEdge=ext2(26,inv(sat(dp(view,keyHalf))),lit(5.0));
    var keyDemand=receiveLight;
    if pruneKey && shadowed() && prunePaneLight && inspectPass!=11{
        // Direct and ambient key terms vanish together on back faces.
        // The indoor window uses raw visibility even on hand geometry.
        let none=lit(0.0);
        let front=branchValue(receiveLight,none,above(key,0.0));
        keyDemand=branchValue(front,branchValue(none,front,hand),indoor);
        // Tile and ordinary skin replace the key term completely. Restore
        // materials with two-sided transmission, wrapped light or fiber sheen.
        keyDemand=branchValue(none,keyDemand,tile);
        keyDemand=branchValue(none,keyDemand,skin);
        keyDemand=branchValue(receiveLight,keyDemand,underfur);
        keyDemand=branchValue(receiveLight,keyDemand,scutes);
        keyDemand=branchValue(receiveLight,keyDemand,feather);
        keyDemand=branchValue(receiveLight,keyDemand,leaf);
    }
    if inspectPass==21{
        // Red is the newly skipped set, green still needs PCF.
        if rayMode>=2{save4(3100,vector(lit(0.0),lit(0.0),lit(0.0),lit(-16.0)));}
        if !shadowed(){return packRay(gray(lit(0.0)));}
        if !prunePaneLight{return vector(lit(0.0),lit(1.0),lit(0.0),lit(1.0));}
        return vector(subf(receiveLight,keyDemand),keyDemand,lit(0.0),lit(1.0));
    }
    let visibility=visibilityAt(x,y,z,sat(ext(4,dp(faceN,sun))),indoor,keyDemand);
    let shadow=branchValue(lit(1.0),plus(lit(0.20),scale(visibility,0.80)),hand);
    if probeGI {indirect=lattice(position,normal);}
    if rayMode>=2 && !earlyTransport{indirect=transport(position,normal,faceN,view,rough,mode,metal,unpackRay(lamp),vault);}
    let reflectedEnergy=plus(lit(0.042),scale(ext2(26,inv(nv),lit(5.0)),0.958));
    let ocularEnergy=plus(lit(0.026),scale(ext2(26,inv(nv),lit(5.0)),0.974));
    let phase=scale(t,0.33);
    var axialSheen=coatSheen(shaftDir,view,sun,nv);
    if vaneRelief && (!plainMaterials || vaneMaterials){
        axialSheen=blend(coatSheen(barbDir,view,sun,nv),axialSheen,spine);
    }
    let vaneSheen=mulf(featherMask,mulf(shadow,mulf(axialSheen,plus(lit(0.74),scale(barbs,0.24)))));
    let tipHeat=sat(scale(subf(plus(mulf(texV,plus(lit(0.37),scale(amount,4.14))),scale(barbs,0.027)),lit(0.723)),3.48));
    let incandescence=mulf(mulf(sq(tipHeat),featherMask),sat(scale(subf(component(21,0),lit(0.064)),4.9)));
    let turbulence=field(plus(scale(x,2.3),phase),plus(scale(z,2.3),scale(tex,1.9)));
    let flow=field(plus(scale(x,6.0),turbulence),plus(scale(z,6.0),scale(phase,1.83)));
    let crust=sat(scale(subf(plus(turbulence,scale(flow,0.42)),lit(0.57)),4.5));
    let molten=plus(lit(0.015),scale(sq(crust),4.8));
    var haze=lit(0.0);
    if settings[6]>0{
        haze=scatter(x,y,z,eye,t,distance);
    }
    var snow=lit(0.0);var rain=lit(0.0);var flash=lit(0.0);
    if shadowed(){let climateRow=lightRow(43);snow=component(climateRow,1);rain=component(climateRow,2);flash=component(climateRow,3);}
    let densityAir=branchValue(outdoorExtinction(y,component(param,1)),lit(0.026),above(component(param,2),59.7));
    let fog=inv(airThroughput(distance,densityAir,snow,rain));
    let canopy=branchValue(lit(1.0),mulf(sat(scale(subf(x,lit(39.0)),0.18)),sat(scale(subf(z,lit(17.0)),0.21))),above(z,60.0));
    var inlay=lit(0.0);
    if !rigidMaterials{
        let prism=above(inv(scale(ext(4,plus(mode,lit(3.07))),40.0)),0.5);
        let inlayEnd=fresh();let plain=fresh();pathBranch(prism,inlayEnd,plain);
        inlay=pathMerge(gray(prismInlay(texU,texV,t)),gray(lit(0.0)),inlayEnd,plain).x;
    }
    let underSky=skyRegion(unpackRay(param));
    var stage=gray(lit(0.0));var inShow=above(lit(0.0),0.5);
    if shadowed(){inShow=above(component(lightRow(43),0),0.5);stage=stageLighting(position,normal,view,rough,inShow);}
    // The pane transport below replaces direct surface lighting. Keep
    // the sky region itself for atmospheric attenuation and diagnostics.
    var receiveSun=underSky;
    if prunePaneLight{
        receiveSun=above(branchValue(receiveLight,lit(0.0),underSky),0.5);
    }
    let solar=evaluateSky(position,normal,view,rough,eye,t,leaf,receiveSun,hairAxis,underfur);
    let solarDay=sat(scale(orbitalDay(t),3.0));
    let underTile=above(branchValue(scale(y,-1.0),lit(0.0),tile),0.15);
    let causticEnd=fresh();let dry=fresh();pathBranch(underTile,causticEnd,dry);
    let bottomFlux=causticFlux(x,z,t,subf(lit(-0.15),y));
    let focused=pathMerge(gray(bottomFlux),gray(lit(1.0)),causticEnd,dry).x;
    var reflected:i64[3];
    var rgb:i64[3];var i:i64=0;
    while i<3 {
        var fire:f64=1.0;var cold:f64=0.49;var sky:f64=0.059;var ice:f64=0.14;
        if i==1{fire=0.194;cold=0.71;sky=0.073;ice=0.75;}
        if i==2{fire=0.029;cold=1.0;sky=0.108;ice=1.0;}
        let pigmentIn=mulf(rayChannel(surfaceRGB,i),blend(rayChannel(bedTint,i),lit(1.0),sat(scale(snow,1.45))));
        var moss:f64=0.483;if i==1{moss=0.491;}if i==2{moss=0.364;}
        let src=blend(pigmentIn,lit(moss),mulf(scale(lichenMask,0.81),inv(sat(scale(snow,1.45)))));
        let stain=scale(mulf(oxide,metal),fire*0.115-0.037);
        let base=mulf(inv(scale(moisture,0.24)),sat(plus(sq(mulf(src,albedo)),plus(stain,scale(mulf(scratch,metal),0.029)))));
        let f0=branchValue(lit(0.026),blend(lit(0.042),base,metal),cornea);
        let f=blend(f0,lit(1.0),fresnel);
        let spec=mulf(mulf(distribution,vis),f);
        let diffuse=scale(mulf(mulf(inv(f),inv(metal)),base),0.31831);
        let warm=mulf(rayChannel(rtVisibility,i),lampIntensity);
        let directLight=mulf(mulf(plus(spec,diffuse),nl),scale(warm,fire*6.0));
        let bounce=plus(scale(lava,fire*3.4),mulf(scale(arc,ice*3.0),sat(dp(normal,norm(s)))));
        // Keep sky fill independent of the key and partition incident energy.
        let keyFresnel=blend(f0,lit(1.0),keyEdge);
        let keyDiffuse=mulf(inv(keyFresnel),inv(metal));
        let skyFill=scale(plus(lit(0.78),scale(normal.y,0.22)),0.24*cold);
        let ambient=plus(mulf(skyFill,clothFill),scale(mulf(keyDiffuse,mulf(key,shadow)),1.54*cold));
        let rim=scale(mulf(sq(inv(nv)),sat(scale(y,0.63))),0.13*cold);
        let sheen=scale(vaneSheen,0.46+fire*0.61);
        var lighting=plus(plus(mulf(base,plus(bounce,ambient)),directLight),plus(rim,sheen));
        let keyReflection=mulf(keySpec,mulf(key,keyFresnel));
        lighting=plus(lighting,scale(mulf(shadow,branchValue(scale(keyReflection,0.23),keyReflection,feather)),cold*1.72));
        if probeGI{var gi=indirect.x;if i==1{gi=indirect.y;}if i==2{gi=indirect.z;}lighting=plus(lighting,mulf(base,gi));}
        if rayMode>=2{
            var radiance=indirect.x;if i==1{radiance=indirect.y;}if i==2{radiance=indirect.z;}
            let responseDry=branchValue(branchValue(ocularEnergy,plus(lit(0.42),scale(reflectedEnergy,0.58)),cornea),blend(blend(reflectedEnergy,sat(base),metal),sat(base),sat(scale(subf(rough,lit(0.5)),18.0))),wetFilm);
            let response=blend(responseDry,plus(lit(0.32),scale(reflectedEnergy,0.68)),wetAmount);
            let delta=mulf(response,ext2(37,radiance,lit(4.0)));
            let filtered=mulf(delta,inv(fog));
            reflected[i]=branchValue(lit(0.0),branchValue(lit(0.0),filtered,hot),river);
            if !paneOptics{lighting=branchValue(blend(mulf(src,radiance),lighting,reflectedEnergy),lighting,transmitted);}
            reflected[i]=branchValue(lit(0.0),branchValue(lit(0.0),reflected[i],transmitted),litPanel);
        }
        let stencilMask=sat(subf(lit(1.0),scale(ext(4,plus(mode,lit(0.5))),16.0)));
        let patina=plus(lit(0.08),scale(sat(scale(subf(wear,lit(0.18)),2.68)),0.91));
        let dusk=plus(lit(0.123*cold),scale(mulf(key,visibility),cold*1.14));
        let morning=plus(lit(0.21*cold+0.105*fire),scale(mulf(key,visibility),cold+3.46*fire));
        let windowLight=plus(branchValue(morning,dusk,daylight),mulf(subf(clothFill,lit(1.0)),branchValue(lit(0.21*cold+0.105*fire),lit(0.123*cold),daylight)));
        let pool=mulf(sat(scale(l.y,1.86)),falloff(scale(plus(sq(l.x),sq(l.z)),1.54)));
        let tungsten=0.36+fire*0.52+cold*0.05;
        let lambert=mulf(base,plus(windowLight,scale(mulf(mulf(pool,nl),warm),tungsten*1.66)));
        let room=plus(lambert,plus(scale(directLight,0.44),scale(mulf(visibility,keyReflection),cold*1.44)));
        lighting=branchValue(room,lighting,indoor);
        let gel=blend(lit(fire),lit(ice),sat(plus(lit(0.5),scale(z,0.024))));
        let bounceTint=plus(lit(0.32*cold),scale(gel,0.48));
        let glazed=plus(mulf(base,mulf(bounceTint,plus(lit(0.19),scale(focused,0.81)))),plus(scale(keyReflection,cold*2.5),directLight));
        lighting=branchValue(glazed,lighting,tile);
        // Approximate shallow and deep subsurface diffusion with two wrapped lobes.
        let scatterWidth=0.22+fire*0.37;
        let shallow=sat(scale(plus(dp(normal,sun),lit(0.16)),0.862));
        let deep=sat(scale(plus(dp(normal,sun),lit(scatterWidth)),1.0/(1.0+scatterWidth)));
        let diffuseSkin=plus(scale(shallow,0.54),scale(deep,0.61));
        let transmission=scale(mulf(sq(inv(nv)),sat(scale(dp(normal,sun),-1.0))),fire*0.39);
        let skinKey=plus(lit(0.18*cold),scale(diffuseSkin,0.78+cold*0.23));
        let skinLight=plus(mulf(base,plus(skinKey,transmission)),plus(directLight,scale(keyReflection,cold*0.68)));
        lighting=branchValue(skinLight,lighting,skin);
        let coatLight=plus(mulf(base,ambient),plus(directLight,mulf(mulf(base,shadow),fiberLobe)));
        lighting=branchValue(coatLight,lighting,underfur);
        let skyBounce=plus(lit(0.21+0.087*cold),scale(sat(normal.y),0.27));
        let scaleLight=plus(mulf(base,plus(skyBounce,scale(mulf(shadow,diffuseSkin),1.53-ice*0.31))),plus(scale(mulf(shadow,keyReflection),1.58),directLight));
        lighting=branchValue(scaleLight,lighting,scutes);
        let chlorophyll=leafLight(base,normal,sun,view,veins,visibility,0.31+fire*0.69+ice*0.38);
        lighting=branchValue(plus(chlorophyll,scale(keyReflection,0.44)),lighting,leaf);
        let fill=plus(lit(0.123),scale(solarDay,0.145));
        let skyLit=plus(mulf(base,scale(rayChannel(solar,i),0.72)),scale(rayChannel(sunGlints,i),0.48));
        let illuminated=plus(plus(mulf(lighting,fill),skyLit),rayChannel(sunMist,i));
        lighting=branchValue(blend(lighting,illuminated,canopy),lighting,underSky);
        if paneOptics{
            lighting=branchValue(rayChannel(indirect,i),lighting,transmitted);
        }else{lighting=branchValue(plus(scale(lighting,0.081),rayChannel(vault,i)),lighting,glassRoof);}
        if areaPass{lighting=plus(lighting,mulf(mulf(base,keyDiffuse),rayChannel(areaFill,i)));}
        let spot=rayChannel(stage,i);
        lighting=branchValue(plus(scale(lighting,0.38),spot),lighting,inShow);
        lighting=plus(lighting,scale(inlay,0.32+0.93*fire+1.53*ice));
        let crustLight=plus(scale(mulf(frozen,plus(lit(0.091),scale(fissure,0.35))),cold),scale(keyReflection,cold*2.7));
        lighting=blend(lighting,plus(scale(lighting,0.43),crustLight),wetAmount);
        let featherLight=scale(incandescence,fire*2.88);
        lighting=plus(lighting,featherLight);
        let litColor=branchValue(mulf(scale(sq(src),2.5),blend(lit(1.0),patina,stencilMask)),lighting,hot);
        let lavaColor=scale(molten,fire);
        let world=branchValue(src,branchValue(lavaColor,litColor,river),litPanel);
        let airBase=plus(lit(sky),mulf(haze,plus(lit(cold),scale(lava,fire*2.7))));
        let air=branchValue(mulf(airBase,plus(lit(0.078),scale(solarDay,0.88))),airBase,underSky);
        let distant=plus(lit(0.167+0.29*cold),scale(haze,0.16));
        let exterior=above(component(param,2),59.7);
        let forestFog=mulf(distant,plus(lit(0.093),scale(solarDay,0.98)));
        let rime=branchValue(mulf(snow,scale(sq(sat(scale(subf(wear,lit(0.62)),3.1))),0.087)),lit(0.0),above(normal.y,0.2));
        let weatherAir=branchValue(forestFog,air,exterior);
        let cloudFront=plus(scale(mulf(flash,sat(plus(lit(0.32),scale(normal.y,0.68)))),cold),mulf(world,inv(scale(rain,0.21))));
        let rainySky=plus(mulf(rayChannel(vault,i),inv(scale(rain,0.76))),scale(flash,cold*2.7));
        let atmosphere=branchValue(rainySky,blend(plus(cloudFront,rime),weatherAir,fog),skyPixel);
        rgb[i]=branchValue(src,atmosphere,ui);
        i+=1;
    }
    if rayMode>=2{
        let guide=plus(normal.y,plus(scale(normal.x,0.44),scale(normal.z,0.19)));
        var marker=branchValue(lit(4.0),guide,ui);
        if receiverFilter{
            // Glass consumes its path in the direct pass. The remaining
            // exclusions have no secondary signal to reconstruct.
            let valid=branchValue(guide,lit(-16.0),transportReceiver);
            marker=branchValue(lit(-16.0),branchValue(lit(-16.0),valid,transmitted),river);
        }
        save4(3100,vector(reflected[0],reflected[1],reflected[2],marker));
    }
    if inspectPass==13{return vector(indirect.x,indirect.y,indirect.z,lit(0.0));}
    if inspectPass==12{return vector(rtVisibility.x,rtVisibility.y,rtVisibility.z,lit(0.0));}
    if inspectPass==11{return vector(visibility,visibility,visibility,lit(0.0));}
    if inspectPass==9{return vector(scale(plus(normal.x,lit(1.0)),0.5),scale(plus(normal.y,lit(1.0)),0.5),scale(plus(normal.z,lit(1.0)),0.5),lit(0.0));}
    return vector(rgb[0],rgb[1],rgb[2],branchValue(lit(0.0),branchValue(scale(distance,-1.0),distance,river),ui));
}
// Midpoint integration along the visible ray. The striated light field and
// rising density move in world space rather than tracking the screen.
fn scatter(x:i64,y:i64,z:i64,eye:Ray,t:i64,distance:i64)->i64{
    let steps=settings[6]*2;
    var snowfall=lit(0.0);if shadowed(){snowfall=component(lightRow(43),1);}
    var sum=lit(0.0);var i:i64=0;
    while i<steps{
        let d=((i as f64)+0.5)/(steps as f64);
        let px=plus(x,scale(eye.x,d));let py=plus(y,scale(eye.y,d));let pz=plus(z,scale(eye.z,d));
        let offset=plus(px,scale(py,0.58));
        let beam=falloff(scale(sq(subf(ext(4,offset),lit(3.96))),5.4));
        let slats=sq(ext(13,plus(scale(pz,1.35),scale(offset,0.83))));
        let scatterG=scale(ext(32,ext2(40,lit(0.15),subf(lit(1.162),scale(mulf(eye.y,ext(32,plus(dp(eye,eye),lit(0.001)))),0.8)))),0.93);
        let rolling=ext(13,plus(scale(px,2.1),subf(scale(py,1.59),scale(t,0.93))));
        let cloud=ext(13,plus(rolling,plus(scale(pz,1.43),subf(scale(py,2.61),scale(t,0.63)))));
        let plumeX=subf(ext(4,px),lit(3.47));
        let vapour=mulf(falloff(scale(sq(plus(plumeX,scale(rolling,0.42))),2.17)),falloff(scale(sq(subf(py,lit(2.4))),0.26)));
        let billow=scale(sq(plus(cloud,lit(1.0))),0.38);
        let density=plus(plus(lit(0.45),scale(cloud,0.25)),mulf(vapour,billow));
        let vortex=ext(13,plus(plus(scale(px,0.68),scale(pz,0.317)),plus(scale(t,1.79),scale(rolling,1.91))));
        let iceDensity=mulf(snowfall,plus(lit(0.96),scale(mulf(cloud,vortex),0.71)));
        sum=plus(sum,mulf(iceDensity,scale(scatterG,1.23)));
        sum=plus(sum,mulf(density,plus(lit(0.39),scale(mulf(mulf(beam,slats),scatterG),5.84))));
        i+=1;
    }
    return mulf(scale(sum,0.36/(steps as f64)),sat(scale(distance,0.098)));
}
// Height-correlated Smith masking and shadowing for the GGX lobe.
fn smithVisibility(nv:i64,nl:i64,a2:i64)->i64{
    let gv=mulf(nl,ext(31,plus(a2,mulf(inv(a2),sq(nv)))));
    let gl=mulf(nv,ext(31,plus(a2,mulf(inv(a2),sq(nl)))));
    return divf(lit(0.5),ext2(40,lit(0.0001),plus(gv,gl)));
}
// Use the same sediment and moss response for visible and refracted terrain.
fn forestBed(x:i64,z:i64,enabled:i64)->Ray{
    let done=fresh();let skip=fresh();pathBranch(enabled,done,skip);
    let humus=field(scale(x,0.42),scale(z,0.42));
    let fragments=field(scale(x,9.21),scale(z,9.21));
    let sand=field(scale(x,47.7),scale(z,47.7));
    let moss=ease(sat(scale(subf(plus(humus,scale(fragments,0.33)),lit(0.52)),3.1)));
    let grit=plus(lit(0.54),plus(scale(fragments,0.52),scale(sand,0.41)));
    let pigment=Ray{x:blend(lit(0.996),lit(0.81),moss),y:blend(lit(0.69),lit(0.89),moss),z:blend(lit(0.81),lit(0.74),moss)};
    return pathMerge(times3(pigment,grit),gray(lit(1.0)),done,skip);
}

// One oriented area emitter per frame. The half axes span a parallelogram.
// Four two-point Gauss nodes occupy the last six rows of the lighting block.
var areaActive:bool=false;var areaPass:bool=false;
var areaPipe:i64=0;var areaLayout:i64=0;
var areaPlain:i64=0;var areaPlainLayout:i64=0;var areaVane:i64=0;var areaVaneLayout:i64=0;
fn areaRow(i:i64,p:Joint,w:f64){
    let j=areaBase+4*i;
    lightRecords[j]=p.x as f32;lightRecords[j+1]=p.y as f32;lightRecords[j+2]=p.z as f32;lightRecords[j+3]=w as f32;
}
fn setAreaLight(center:Joint,u:Joint,v:Joint,radiance:Joint){
    let axis=jcross(u,v);let weight=jlength(axis);areaActive=weight>0.000001;
    if !areaActive{return;}
    var i:i64=0;while i<4{
        var a=0.57735026919;var b=0.57735026919;
        if i%2==0{a= -a;}if i<2{b= -b;}
        areaRow(i,offsetJoint(offsetJoint(center,u,a),v,b),weight);i+=1;
    }
    areaRow(4,unitJoint(axis),0.0);areaRow(5,radiance,0.0);
}
fn areaIrradiance(p:Ray,n:Ray,faceN:Ray,demand:i64)->Ray{
    let base=asIndex(lit((areaBase/4) as f64));
    let axis=unpackRay(lightRow(integerOp(128,base,47)));
    let color=unpackRay(lightRow(integerOp(128,base,48)));
    // Every sample is in one plane. Reject its back side and inactive
    // receivers once, before the loop and the four visibility queries.
    let centerRay=diff3(p,unpackRay(lightRow(base)));
    let end=fresh();let skip=fresh();pathBranch(above(mulf(demand,dp(axis,centerRay)),0.0),end,skip);
    let first=vector(lit(0.0),lit(0.0),lit(0.0),lit(0.0));
    let entry=fresh();let head=fresh();let body=fresh();let tail=fresh();let done=fresh();
    let value=fresh();let next=fresh();
    op(2,249);word(entry);op(2,248);word(entry);op(2,249);word(head);op(2,248);word(head);
    op(7,245);word(4);word(value);word(first);word(entry);word(next);word(tail);
    let i=component(value,3);let more=above(subf(lit(4.0),i),0.0);
    op(4,246);word(done);word(tail);word(2);op(4,250);word(more);word(body);word(done);op(2,248);word(body);
    let sample=lightRow(integerOp(128,base,asIndex(i)));
    let delta=diff3(unpackRay(sample),p);let dir=norm(delta);
    let projected=mulf(sat(dp(n,dir)),sat(scale(dp(axis,dir),-1.0)));
    let area=component(sample,3);
    let gain=mulf(projected,divf(area,plus(area,scale(dp(delta,delta),3.141592654))));
    var visible=gray(lit(1.0));
    if rayMode!=0{visible=localVisibility(p,faceN,delta,false,gain,false);}
    let sum=sum3(unpackRay(value),times3(visible,gain));
    let updated=vector(sum.x,sum.y,sum.z,plus(i,lit(1.0)));
    op(2,249);word(tail);op(2,248);word(tail);op(4,83);word(4);word(next);word(updated);
    op(2,249);word(head);op(2,248);word(done);
    return pathMerge(product(color,unpackRay(value)),gray(lit(0.0)),end,skip);
}
