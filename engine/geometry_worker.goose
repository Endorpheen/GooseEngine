// A geometry producer owns a disjoint, pre-reserved range of the current
// vertex slot. All transforms and colors in its staging area are private.
var geometryQueue:i64=0;
var geometryRunning:bool=false;
var geometryPending:bool=false;
var geometryOutput:i64=0;
var geometryStaging:f32[864];
var geometryUsed:i64=0;
var geometryRed:f64=0.0;var geometryGreen:f64=0.0;var geometryBlue:f64=0.0;var geometryGrain:f64=0.0;
var geometryX:f64=0.0;var geometryZ:f64=0.0;var geometryC:f64=1.0;var geometryS:f64=0.0;
var geometryDark:bool=false;
fn startGeometry(callback:MixerEntry){
    if option("GOOSE_THREADS\0",3)<3{return;}
    geometryQueue=record(0);
    if sem_init(addr(geometryQueue),0,0)!=0{return;}
    if sem_init(addr(geometryQueue+32),0,0)!=0{sem_destroy(addr(geometryQueue));return;}
    geometryRunning=pthread_create(addr(geometryQueue+64),0,callback,null)==0;
    if geometryRunning{puts(cs("Parallel geometry worker\0"));}
    else{sem_destroy(addr(geometryQueue));sem_destroy(addr(geometryQueue+32));}
}
fn reserveGeometry(count:i64){
    flushMesh();
    if countV+dynamicBase+count>sceneVertices{finish(11);}
    geometryOutput=vertexMap+48*(countV+dynamicBase);geometryUsed=0;countV+=count;
    geometryX=originX;geometryZ=originZ;geometryC=rotC;geometryS=rotS;geometryDark=silhouette;
    geometryPending=true;put(geometryQueue+80,count);sem_post(addr(geometryQueue));
}
fn joinGeometry(){
    if geometryPending{waitSignal(geometryQueue+32);geometryPending=false;}
}
fn stopGeometry(){
    if !geometryRunning{return;}
    joinGeometry();put(geometryQueue+80,0);sem_post(addr(geometryQueue));
    pthread_join(read64(geometryQueue+64),0);
    sem_destroy(addr(geometryQueue));sem_destroy(addr(geometryQueue+32));geometryRunning=false;
}
fn batchMaterial(worker:bool,r:f64,g:f64,b:f64,m:f64){
    if worker{geometryRed=r;geometryGreen=g;geometryBlue=b;geometryGrain=m;}
    else{material(r,g,b,m);}
}
fn batchPoint(worker:bool,x:f64,y:f64,z:f64,u:f64,v:f64,l:f64,n:Joint){
    if !worker{
        point(x,y,z,u,v,l);
        if smoothVanes{
            let j=(buffered-1)*12;var c=1.0;var s=0.0;if modelOn{c=rotC;s=rotS;}
            data[j+3]=railCode(u,v) as f32;data[j+7]=(n.x*s+n.z*c) as f32;
            data[j+8]=(n.x*c-n.z*s) as f32;data[j+9]=n.y as f32;
        }
        return;
    }
    let i=geometryUsed*12;
    geometryStaging[i]=(geometryX+geometryC*(x-geometryX)-geometryS*(z-geometryZ)) as f32;
    geometryStaging[i+1]=y as f32;
    geometryStaging[i+2]=(geometryZ+geometryS*(x-geometryX)+geometryC*(z-geometryZ)) as f32;
    geometryStaging[i+3]=1.0;geometryStaging[i+4]=(geometryRed*l) as f32;
    geometryStaging[i+5]=(geometryGreen*l) as f32;geometryStaging[i+6]=(geometryBlue*l) as f32;
    if geometryDark && geometryRed<2.6{geometryStaging[i+4]=0.039;geometryStaging[i+5]=0.027;geometryStaging[i+6]=0.052;}
    geometryStaging[i+7]=1.0;geometryStaging[i+8]=(u*18.0) as f32;geometryStaging[i+9]=(v*18.0) as f32;
    geometryStaging[i+10]=geometryGrain as f32;geometryStaging[i+11]=1.0;geometryUsed+=1;
    if smoothVanes{
        geometryStaging[i+3]=railCode(u,v) as f32;geometryStaging[i+7]=(n.x*geometryS+n.z*geometryC) as f32;
        geometryStaging[i+8]=(n.x*geometryC-n.z*geometryS) as f32;geometryStaging[i+9]=n.y as f32;
    }
    if geometryUsed==72{
        memcpy(geometryOutput,unsafe_c_bits(unsafe_c_address<c_ptr<f32>>(geometryStaging[0])) as i64,3456);
        geometryUsed=0;geometryOutput+=3456;
    }
}

// Persistent lanes. Each mailbox owns two semaphores and a native thread ID.
// The producer never publishes a new pose before the preceding join.
var rigMail:i64=0;var rigWorkers:i64=0;var rigPending:bool=false;
fn startRigs(callback:MixerEntry){
    rigMail=record(0);cursor+=512;
    var limit=option("GOOSE_THREADS\0",6)-3;
    while rigWorkers<3 && rigWorkers<limit{
        let lane=rigMail+256*rigWorkers;
        if sem_init(addr(lane),0,0)!=0{break;}
        if sem_init(addr(lane+32),0,0)!=0{sem_destroy(addr(lane));break;}
        let context=unsafe_c_ptr<c_ptr<void>>((rigWorkers+1) as u64);
        if pthread_create(addr(lane+64),0,callback,context)!=0{
            sem_destroy(addr(lane+32));sem_destroy(addr(lane));break;
        }
        rigWorkers+=1;
    }
    logNum("Rig workers %ld\n\0",rigWorkers);
}
fn stopRigs(){
    while rigWorkers>0{
        rigWorkers-=1;let lane=rigMail+256*rigWorkers;
        put(lane+80,0);sem_post(addr(lane));pthread_join(read64(lane+64),0);
        sem_destroy(addr(lane));sem_destroy(addr(lane+32));
    }
}
