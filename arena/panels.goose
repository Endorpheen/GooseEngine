fn panel(x:f64,y:f64,z:f64,w:f64,h:f64){
    definePage(x,y,z,sqrt(w*w+h*h)*0.55);
    var detail:i64=0;
    while detail<=1{
        startDetail(detail);
        let rim=0.042;
        var s:f64= -1.0;
        while s<=1.0{
            bronze();box(x+s*(w*0.5-rim),y,z,rim*1.6,h,0.048);
            steel();box(x,y+s*(h*0.5-rim),z,w-0.15,rim*1.6,0.054);
            if detail==1{
                var e:f64= -1.0;
                while e<=1.0{
                    steel();box(x+s*(w*0.5-0.104),y+e*(h*0.5-0.112),z,0.135,0.135,0.077);
                    bronze();sleeve(x+s*(w*0.5-0.104),y+e*(h*0.5-0.112),z-0.054,0.033,0.051,0.027,6);
                    e+=2.0;
                }
            }
            s+=2.0;
        }
        if detail==1{
            var i:i64=0;
            while i<8{
                let b=y-h*0.28+(i as f64)*h*0.077;
                iron();box(x,b,z,w*0.61,0.056,0.057);
                steel();box(x,b+0.026,z-0.032,w*0.59,0.019,0.023);
                i+=1;
            }
        }
        endDetail();detail+=1;
    }
}
fn detailPages(){
    if !streaming{return;}
    var wing:f64= -1.0;while wing<=1.0{
        var bay:i64= -5;while bay<=5{
            let x=(bay as f64)*4.91;
            panel(x,3.8,wing*42.615,3.03,4.2);panel(x,8.9,wing*42.615,3.03,4.3);bay+=1;
        }
        wing+=2.0;
    }
    var s:f64= -1.0;
    while s<=1.0{
        var i:i64=0;
        while i<23{
            let x=(i as f64)*2.45-26.95;
            if portalGap(x){i+=1;continue;}
            panel(x,2.1,s*22.38,1.97,2.6);panel(x,6.18,s*22.38,1.97,2.6);
            i+=1;
        }
        i=0;
        while i<5{
            let z= -10.0+5.0*(i as f64);
            panel(s*5.45,3.54,z-0.93,1.53,4.59);i+=1;
        }
        panel(s*2.08,1.01,-5.025,0.95,1.16);
        panel(s*2.08,1.01,5.025,0.95,1.16);
        panel(s*3.4,1.32,-17.85,2.19,1.62);
        panel(s*14.8,1.17,-5.44,1.82,1.51);
        panel(s*14.8,1.17,5.44,1.82,1.51);
        s+=2.0;
    }
}
