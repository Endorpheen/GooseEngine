// Filter only the radiance pyramid. The scene and depth sample stay native.
var levels:i64=6;
var radiance:i64=0;
var barrierRecord:i64=0;
var mipRegion:i64=0;
fn preparePyramid(){
    let info=record(15);wide(info+24,read64(hdrTarget+8));put(info+32,1);put(info+36,97);
    put(info+56,1);put(info+64,levels);put(info+72,1);
    let out=record(0);
    check(vkCreateImageView(device,addr(info),0,addr(out)));radiance=read64(out);
    barrierRecord=record(45);mipRegion=record(1);
    put(barrierRecord+32,4294967295);put(barrierRecord+36,4294967295);
    wide(barrierRecord+40,read64(hdrTarget+8));put(barrierRecord+48,1);put(barrierRecord+64,1);
    put(mipRegion+12,1);put(mipRegion+36,1);put(mipRegion+40,1);put(mipRegion+52,1);put(mipRegion+76,1);
}
fn mipBarrier(first:i64,n:i64,old:i64,next:i64,src:i64,dst:i64,a:i64,b:i64){
    let o=barrierRecord;put(o+16,src);put(o+20,dst);put(o+24,old);put(o+28,next);put(o+52,first);put(o+56,n);
    vkCmdPipelineBarrier(commands,a,b,0,0,0,0,0,1,addr(o));
}
fn makePyramid(){
    let im=read64(hdrTarget+8);
    mipBarrier(1,levels-1,0,7,0,4096,1,4096);
    var i:i64=1;
    while i<levels{
        let r=mipRegion;
        put(r+4,i-1);put(r+28,width>>(i-1));put(r+32,height>>(i-1));
        put(r+44,i);put(r+68,width>>i);put(r+72,height>>i);
        vkCmdBlitImage(commands,im,6,im,7,1,addr(r),1);
        mipBarrier(i,1,7,6,4096,2048,4096,4096);
        i+=1;
    }
    mipBarrier(0,levels,6,5,2048,32,4096,128);
}
