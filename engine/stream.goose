// Logical detail pages live in host storage, independent of physical draw slots.
// A visible page can never evict a slot used by the same draw list.
extern fn calloc(n:i64,size:i64)->i64;
extern fn free(p:i64);
var pageStore:i64=0;
var pageIDs:i64[512];
var pageCounts:i64[1024];
var pageCoord:f64[2048];
var residency:i64[128];
var lastUse:i64[128];
var pageTotal:i64=0;
var pageBuffer:i64=0;
var pageCommands:i64=0;
var pageMemory:i64=0;
var pageArgs:i64=0;
var pageTick:i64=0;
var residentCount:i64=0;
var pageUploads:i64=0;
var finePages:i64=0;
var pageCursor:i64=0;
var sourceMap:i64=0;
var sourceCount:i64=0;
var streaming:bool=false;
var savedBase:i64=0;

fn openPages(){
    pageTotal=0;pageTick=0;pageUploads=0;streaming=vertexMap!=0;
    if !streaming{return;}
    pageStore=calloc(1024,1024*48);if pageStore==0{finish(88);}
    var i:i64=0;while i<128{residency[i]= -1;lastUse[i]=0;i+=1;}
}
fn definePage(x:f64,y:f64,z:f64,radius:f64){
    if pageTotal>=512{finish(88);}
    let i=pageTotal*4;pageCoord[i]=x;pageCoord[i+1]=y;pageCoord[i+2]=z;pageCoord[i+3]=radius;
    pageIDs[pageTotal]= -1;pageTotal+=1;
}
fn startDetail(detail:i64){
    sourceCount=countV;sourceMap=vertexMap;savedBase=dynamicBase;
    dynamicBase=0;countV=0;buffered=0;
    pageCursor=2*(pageTotal-1)+detail;vertexMap=pageStore+pageCursor*1024*48;
}
fn endDetail(){
    if countV>1024{finish(89);}
    flushMesh();pageCounts[pageCursor]=countV;
    countV=sourceCount;vertexMap=sourceMap;dynamicBase=savedBase;
}
fn preparePages(){
    if pageTotal==0{return;}
    pageCursor=record(0);
    pageBuffer=buffer(128*1024*48,128);pageMemory=bindResource(read64(pageBuffer),false);
    pageCommands=buffer(128*16,256);pageArgs=bindResource(read64(pageCommands),false);
    logNum("Virtual geometry pages %ld\n\0",pageTotal);
}
fn renderPages(){
    if pageTotal==0{return;}
    pageTick+=1;residentCount=0;finePages=0;
    let c=cos(yaw);let s=sin(yaw);let u=sin(pitch);let v=cos(pitch);
    let extent=(width as f64)/(height as f64)/1.48;
    var i:i64=0;
    while i<pageTotal{
        let j=i*4;let id=i;i+=1;
        let x=pageCoord[..][j]-eyeX;let y=pageCoord[..][j+1]-eyeY;let z=pageCoord[..][j+2]-eyeZ;
        let r=pageCoord[..][j+3];let horizontal=x*s+z*c;let d=horizontal*v+y*u;
        if d< -r || absf(c*x-s*z)>extent*maxf(0.0,d)+2.5*r || absf(y*v-horizontal*u)>d/1.48+1.6*r{continue;}
        let size=r*(height as f64)*0.74/maxf(d,0.12);
        // Detail below one projected pixel is represented by the parent wall.
        if size<17.0{continue;}
        var key=id*2;
        if size>57.0{key+=1;finePages+=1;}
        var slotIndex=pageIDs[..][id];
        if slotIndex<0 || residency[..][slotIndex]!=key{
            slotIndex= -1;var oldest=pageTick;
            var k:i64=0;
            while k<128{
                if lastUse[..][k]<oldest {slotIndex=k;oldest=lastUse[..][k];if oldest==0{break;}}
                k+=1;
            }
            if slotIndex<0{finish(90);}
            let prev=residency[..][slotIndex];
            if prev>=0 && pageIDs[..][prev/2]==slotIndex{pageIDs[prev/2]= -1;}
            residency[slotIndex]=key;pageIDs[id]=slotIndex;pageUploads+=1;
            memcpy(pageMemory+slotIndex*1024*48,pageStore+key*1024*48,pageCounts[..][key]*48);
        }
        lastUse[slotIndex]=pageTick;
        put(pageCursor,pageCounts[..][key]);put(pageCursor+4,1);put(pageCursor+8,slotIndex*1024);put(pageCursor+12,0);
        memcpy(pageArgs+residentCount*16,addr(pageCursor),16);residentCount+=1;
    }
    if residentCount>0{
        vkCmdBindVertexBuffers(commands,0,1,addr(pageBuffer),addr(pageBuffer+8));
        if indirect{vkCmdDrawIndirect(commands,read64(pageCommands),0,residentCount,16);}
        else{
            var k:i64=0;
            while k<residentCount{vkCmdDrawIndirect(commands,read64(pageCommands),k*16,1,16);k+=1;}
        }
        vkCmdBindVertexBuffers(commands,0,1,addr(vertices),addr(vertices+8));
    }
}
fn closePages(){
    if pageStore==0{return;}
    vkDestroyBuffer(device,read64(pageBuffer),0);vkDestroyBuffer(device,read64(pageCommands),0);
    free(pageStore);pageStore=0;streaming=false;
}
