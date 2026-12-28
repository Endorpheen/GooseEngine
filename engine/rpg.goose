// A state is a node local to a quest. Events can come from dialogue or
// the world. Check the entire transition before consuming a unique item.
struct QuestEdge {quest:i64,node:i64,event:i64,next:i64,need:i64,take:bool,give:i64}
var questEdges:QuestEdge[128];
var branchCount:i64=0;
var questStages:i64[32];
var items:i64=0;
fn clearProgress(){
    items=0;var i:i64=0;while i<questStages.len{questStages[i]=0;i+=1;}
}
fn linkQuest(q:i64,node:i64,event:i64,next:i64,need:i64,take:bool,give:i64){
    if branchCount>=questEdges.len || q<0 || q>=questStages.len || node<0 || next<0 || node>255 || next>255 || need<0 || need>52 || give<0 || give>52{finish(201);}
    questEdges[branchCount]=QuestEdge{quest:q,node:node,event:event,next:next,need:need,take:take,give:give};
    branchCount+=1;
}
fn owns(id:i64)->bool{return id>0 && id<=52 && (items&(1<<(id-1)))!=0;}
fn questEvent(q:i64,event:i64)->bool{
    var i:i64=0;
    while i<branchCount{
        let e=questEdges[..][i];i+=1;
        if e.quest!=q || e.event!=event || e.node!=questStages[..][q]{continue;}
        if (e.need!=0 && !owns(e.need)) || owns(e.give){continue;}
        if e.take && e.need>0{items=items-(1<<(e.need-1));}
        if e.give>0{items=items|(1<<(e.give-1));}
        questStages[q]=e.next;return true;
    }
    return false;
}
fn writeProgress(dst:f64[:]){
    dst[0]=items as f64;
    var i:i64=0;while i<questStages.len{dst[i+1]=questStages[..][i] as f64;i+=1;}
}
fn readProgress(src:const f64[:]){
    clearProgress();
    if src.len<33 || !(src[0]>=0.0 && src[0]<4503599627370496.0){return;}
    var i:i64=0;while i<questStages.len{
        let n=src[i+1];if !(n>=0.0 && n<=255.0) || n!=(n as i64) as f64{clearProgress();return;}
        questStages[i]=n as i64;i+=1;
    }
    items=src[0] as i64;
}
