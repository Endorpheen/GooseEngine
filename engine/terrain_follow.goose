// Row-major square tiles, with two triangles per cell and the shared
// diagonal from (1,0) to (0,1). Addresses refer to the current frame slot.
struct TerrainGrid {x:f64,z:f64,cols:i64,rows:i64,cells:i64,side:f64,first:i64}
var terrainGrid:TerrainGrid;var terrainEnd:i64=0;
fn beginTerrain(x:f64,z:f64,cols:i64,rows:i64,cells:i64,side:f64){
    deepestTrack=0.0;
    terrainGrid=TerrainGrid{x:x,z:z,cols:cols,rows:rows,cells:cells,side:side,first:countV+dynamicBase};
}
fn endTerrain(){
    let g=terrainGrid;
    if countV+dynamicBase-g.first!=6*g.cols*g.rows*g.cells*g.cells || g.first%3!=0{finish(181);}
    terrainEnd=jobCount;
}
fn packTerrain(){
    let g=terrainGrid;
    if terrainEnd==0 || g.cols<1 || g.rows<1{finish(181);}
    rows[28]=g.x as f32;rows[29]=g.z as f32;rows[30]=(g.first/3) as f32;rows[31]=g.cols as f32;
    rows[32]=g.rows as f32;rows[33]=g.cells as f32;rows[34]=g.side as f32;rows[35]=0.0;
}
fn groundCorner(address:i64)->Ray{
    let p=fresh();let color=fresh();
    load4(p,probePtr(address));load4(color,probePtr(integerOp(128,address,44)));
    return Ray{x:component(p,1),y:component(color,3),z:lit(0.0)};
}
fn terrainCellCoord(position:i64,start:i64,tiles:i64,side:i64,cells:i64)->i64{
    let local=mulf(divf(subf(position,start),side),cells);
    return ext2(37,ext2(40,lit(0.0),local),subf(mulf(tiles,cells),lit(0.001)));
}
fn renderedGround(palette:i64,x:i64,z:i64,enabled:i64)->Ray{
    let done=fresh();let skip=fresh();pathBranch(enabled,done,skip);
    let meta=atVertex(integerOp(128,palette,50));
    let dims=atVertex(integerOp(128,palette,asIndex(lit(8.0))));
    let cols=component(meta,3);let cells=component(dims,1);let side=component(dims,2);
    let gx=terrainCellCoord(x,component(meta,0),cols,side,cells);
    let gz=terrainCellCoord(z,component(meta,1),component(dims,0),side,cells);
    let ix=ext(8,gx);let iz=ext(8,gz);
    let tx=ext(8,divf(ix,cells));let tz=ext(8,divf(iz,cells));
    let tile=plus(tx,mulf(tz,cols));
    let cell=plus(subf(ix,mulf(tx,cells)),mulf(subf(iz,mulf(tz,cells)),cells));
    let u=subf(gx,ix);let v=subf(gz,iz);let sum=plus(u,v);
    let upper=above(sum,1.0);
    let index=plus(cell,mulf(tile,sq(cells)));
    let triangle=plus(component(meta,2),plus(scale(index,2.0),branchValue(lit(1.0),lit(0.0),upper)));
    let a=integerOp(132,asIndex(triangle),3006);let b=integerOp(128,a,46);let c=integerOp(128,b,46);
    let wa=branchValue(inv(u),inv(sum),upper);let wb=branchValue(inv(v),u,upper);
    let wc=branchValue(subf(sum,lit(1.0)),v,upper);
    let result=sum3(sum3(times3(groundCorner(a),wa),times3(groundCorner(b),wb)),times3(groundCorner(c),wc));
    return pathMerge(result,gray(lit(0.0)),done,skip);
}

// The terrain shader replaces Y, then subtracts the strongest weighted
// depression. Anchored vegetation adds the interpolated result to posed Y.
var clipGround:bool=false;
var deepestTrack:f64=0.0;var tileDepression:f64=0.0;
fn trackDepthLimit()->f64{
    var depth=0.0;var i:i64=0;
    while i<16{
        // Third component of palette row 5 + 3*i, as in compactSoil.
        depth=maxf(depth,rows[..][22+12*i] as f64);i+=1;
    }
    return depth;
}
fn groundAmplitude()->f64{
    // The entrance ramp and basin fade are convex blends. The bowl only
    // matters at normalized squared distances below basinLimit.
    return reliefA+reliefB+reliefC+reliefD+basinRelief*maxf(1.0,basinLimit-1.0);
}
