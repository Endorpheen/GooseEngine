// Single producer and a persistent audio worker. Game state is immutable
// between submitMix and completeMix. The renderer owns separate buffers.
type MixerEntry=c_fnptr(c_ptr<void>)->c_ptr<void>;
extern fn pthread_create(id:i64,attr:i64,entry:MixerEntry,ctx:c_ptr<void>)->i32;
extern fn pthread_join(id:i64,result:i64)->i32;
extern fn sem_init(handle:i64,shared:i32,value:i32)->i32;
extern fn sem_post(handle:i64)->i32;
extern fn sem_wait(handle:i64)->i32;
extern fn sem_destroy(handle:i64)->i32;
var mixQueue:i64=0;
var hasWorker:bool=false;
var mixing:bool=false;
fn waitSignal(p:i64){
    while sem_wait(addr(p))!=0{}
}
export fn mixWorker(ctx:c_ptr<void>)->c_ptr<void>{
    while true{
        waitSignal(mixQueue);
        let frames=get(mixQueue+80);
        if frames==0{break;}
        renderSound(frames);sem_post(addr(mixQueue+32));
    }
    return ctx;
}
fn startWorker(){
    if option("GOOSE_THREADS\0",2)<2{return;}
    mixQueue=record(0);
    if sem_init(addr(mixQueue),0,0)!=0{return;}
    if sem_init(addr(mixQueue+32),0,0)!=0{sem_destroy(addr(mixQueue));return;}
    let entry=unsafe_c_callback<MixerEntry>(mixWorker);
    hasWorker=pthread_create(addr(mixQueue+64),0,entry,null)==0;
    if hasWorker{puts(cs("Parallel audio worker\0"));}
    else{sem_destroy(addr(mixQueue));sem_destroy(addr(mixQueue+32));}
}
fn submitMix(n:i64){
    if !hasWorker{renderSound(n);return;}
    put(mixQueue+80,n);mixing=true;sem_post(addr(mixQueue));
}
fn completeMix(){
    if mixing{waitSignal(mixQueue+32);mixing=false;}
}
fn stopWorker(){
    if !hasWorker{return;}
    completeMix();put(mixQueue+80,0);sem_post(addr(mixQueue));
    pthread_join(read64(mixQueue+64),0);
    sem_destroy(addr(mixQueue));sem_destroy(addr(mixQueue+32));hasWorker=false;
}
