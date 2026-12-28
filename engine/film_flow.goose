// Height field for a thin viscous film. Exchange equal and opposite fluxes
// across each face, with closed boundaries and slow drainage.
var fluidDepth:f32[2401];var fluxDelta:f32[2401];var fluidClock:f64= -1.0;
var fluidContacts:i64=0;
fn exchangeFilm(i:i64,j:i64,k:f64){
    let flow=((fluidDepth[..][i]-fluidDepth[..][j]) as f64)*k;
    fluxDelta[i]=fluxDelta[..][i]-(flow as f32);fluxDelta[j]=fluxDelta[..][j]+(flow as f32);
}
fn advanceFilm(dt:f64,drain:f64){
    let k=clamp(dt*3.71,0.0,0.21);var i:i64=0;
    while i<2401{
        if i%49<48{exchangeFilm(i,i+1,k);}
        if i<2352{exchangeFilm(i,i+49,k);}
        i+=1;
    }
    i=0;while i<2401{
        fluidDepth[i]=maxf(0.0,((fluidDepth[..][i]+fluxDelta[..][i]) as f64)*(1.0-drain*dt)) as f32;
        fluxDelta[i]=0.0;i+=1;
    }
}
fn depositFilm(u:f64,v:f64,volume:f64){
    let x=clamp(u*48.0,0.0,48.0) as i64;let z=clamp(v*48.0,0.0,48.0) as i64;
    let i=z*49+x;fluidDepth[i]=fluidDepth[..][i]+(volume as f32);fluidContacts+=1;
}
fn filmVertex(x:f64,y:f64,z:f64,i:i64,j:i64){
    let k=i+j*49;let depth=fluidDepth[..][k] as f64;
    let dx=(fluidDepth[..][k-1]-fluidDepth[..][k+1]) as f64;let dz=(fluidDepth[..][k-49]-fluidDepth[..][k+49]) as f64;
    let wet=sat01(depth*168.0);material(0.361-0.153*wet,0.026,0.038,-0.431);
    curved(x+((i as f64)-24.0)*0.25,y+minf(depth,0.042),z+((j as f64)-24.0)*0.25,dx*2.0,1.0,dz*2.0);
}
fn filmMesh(x:f64,y:f64,z:f64){
    var j:i64=1;while j<47{
        var i:i64=1;while i<47{
            let u=i-24;let v=j-24;let q=i+j*49;
            if u*u+v*v<472 && fluidDepth[..][q]+fluidDepth[..][q+1]+fluidDepth[..][q+49]>0.0011{
                filmVertex(x,y,z,i,j);filmVertex(x,y,z,i,j+1);filmVertex(x,y,z,i+1,j);
                filmVertex(x,y,z,i+1,j);filmVertex(x,y,z,i,j+1);filmVertex(x,y,z,i+1,j+1);
            }
            i+=1;
        }
        j+=1;
    }
}
fn rainSamples(x:f64,y:f64,z:f64,t:f64,dt:f64,drawDrops:bool){
    if drawDrops{changingTopology();}
    var i:i64=0;while i<720{
        let k=i as f64;i+=1;let a=k*2.399963;let radius=5.21*sqrt(noise(k,1.0));
        let u=cos(a)*radius;let v=sin(a)*radius;
        let cycle=1.84+0.26*noise(k,4.0);let q=t/cycle+noise(k,3.0);let phase=(q-floor(q))*cycle;
        let flight=1.755;let elapsed=phase-flight;
        if elapsed<0.0{
            if !drawDrops{continue;}
            let h=y+4.905*(flight*flight-phase*phase);let r=0.011+0.009*noise(k,0.32);
            material(1.26,0.025,0.052,-0.417);
            let d=0.077+phase*0.072;
            meshTriangle(x+u-r,h,z+v,x+u+r,h,z+v,x+u,h+d,z+v+0.022);
            meshTriangle(x+u,h,z+v-r,x+u,h,z+v+r,x+u-0.018,h+d,z+v);
        }else{
            if elapsed<dt{depositFilm(0.5+u/12.0,0.5+v/12.0,0.009+0.013*noise(k,3.9));}
            if !drawDrops{continue;}
            var j:i64=0;while j<4{
                let b=a+1.57*(j as f64);let speed=0.58+noise(k,b)*0.95;
                let height=y+elapsed*(speed-4.905*elapsed);
                if height>y{
                    let dx=x+u+elapsed*speed*cos(b);let dz=z+v+elapsed*speed*sin(b);
                    material(0.73,0.053,0.046,-0.431);
                    meshTriangle(dx-0.012,height,dz,dx+0.012,height,dz,dx+0.011,height+0.035,dz+0.015);
                }
                j+=1;
            }
        }
    }
}
