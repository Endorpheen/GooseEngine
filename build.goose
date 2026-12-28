// Use the system linker driver only for ELF startup objects and system libraries.
extern fn fopen(path:i64,mode:i64)->i64;
extern fn fread(data:i64,size:i64,count:i64,file:i64)->i64;
extern fn fwrite(data:i64,size:i64,count:i64,file:i64)->i64;
extern fn ferror(file:i64)->i32;
extern fn fclose(file:i64)->i32;
extern "exit" fn finish(code:i32);
extern fn fork()->i32;
extern fn waitpid(pid:i32,status:i64,flags:i32)->i32;
extern fn execv(path:i64,argv:i64)->i32;
extern fn puts(p:i64)->i32;
fn strptr(s:const u8[:])->i64{return unsafe_c_bits(unsafe_c_slice_data<c_ptr<const u8>>(s)) as i64;}
var chunk:u8[16384];
var args:i64[16];
var out:i64=0;
fn includeFile(file:const u8[:]){
    let f=fopen(strptr(file),strptr("rb\0"));
    if f==0 {puts(strptr(file));finish(1);}
    let ptr=unsafe_c_bits(unsafe_c_address<c_ptr<u8>>(chunk[0])) as i64;
    while true{
        let n=fread(ptr,1,16384,f);
        if n==0{break;}
        if fwrite(ptr,1,n,out)!=n {finish(2);}
    }
    if ferror(f)!=0 || fclose(f)!=0 {finish(3);}
    fwrite(strptr("\n"),1,1,out);
}
fn run(){
    let pid=fork();
    if pid<0{finish(4);}
    if pid==0{
        execv(args[0],unsafe_c_bits(unsafe_c_address<c_ptr<i64>>(args[0])) as i64);
        finish(5);
    }
    var status:i32=0;
    if waitpid(pid,unsafe_c_bits(unsafe_c_address<c_ptr<i32>>(status)) as i64,0)!=pid || status!=0 {finish(6);}
}
fn buildOne(source:const u8[:],obj:const u8[:],exe:const u8[:],game:bool){
    out=fopen(strptr(source),strptr("wb\0"));
    if out==0{finish(7);}
    includeFile("engine/platform.goose\0");
    includeFile("engine/present.goose\0");
    includeFile("engine/shared.goose\0");
    includeFile("engine/transfer.goose\0");
    includeFile("engine/fabric.goose\0");
    includeFile("engine/organic.goose\0");
    includeFile("engine/light.goose\0");
    includeFile("engine/volume.goose\0");
    includeFile("engine/embers.goose\0");
    includeFile("engine/post.goose\0");
    includeFile("engine/pyramid.goose\0");
    includeFile("engine/projectors.goose\0");
    includeFile("arena/show.goose\0");
    includeFile("engine/sky.goose\0");
    includeFile("engine/shadows.goose\0");
    includeFile("engine/shadow_cache.goose\0");
    includeFile("engine/indirect.goose\0");
    includeFile("engine/stream.goose\0");
    includeFile("arena/panels.goose\0");
    includeFile("engine/acceleration.goose\0");
    includeFile("engine/glass.goose\0");
    includeFile("engine/lamp_clearance.goose\0");
    includeFile("engine/paths.goose\0");
    includeFile("engine/hit_cache.goose\0");
    includeFile("engine/probes.goose\0");
    includeFile("engine/reconstruct.goose\0");
    includeFile("engine/shaders.goose\0");
    includeFile("engine/vulkan.goose\0");
    includeFile("engine/mesh.goose\0");
    includeFile("engine/world.goose\0");
    includeFile("engine/navigation.goose\0");
    includeFile("engine/lifts.goose\0");
    includeFile("arena/utilities.goose\0");
    includeFile("arena/warden.goose\0");
    includeFile("arena/flock.goose\0");
    includeFile("engine/window.goose\0");
    includeFile("engine/ui.goose\0");
    includeFile("engine/audio.goose\0");
    includeFile("engine/dialogue.goose\0");
    includeFile("arena/lines.goose\0");
    includeFile("engine/workers.goose\0");
    includeFile("engine/geometry_worker.goose\0");
    includeFile("engine/rpg.goose\0");
    includeFile("arena/oracles.goose\0");
    includeFile("arena/medium.goose\0");
    includeFile("arena/journey.goose\0");
    includeFile("arena/menu.goose\0");
    includeFile("arena/session.goose\0");
    includeFile("tests/replay.goose\0");
    includeFile("tests/terrain_follow.goose\0");
    includeFile("tests/floor.goose\0");
    includeFile("arena/film.goose\0");
    includeFile("arena/apartment.goose\0");
    includeFile("engine/surfaces.goose\0");
    includeFile("arena/combat.goose\0");
    includeFile("arena/arsenal.goose\0");
    includeFile("arena/guns.goose\0");
    includeFile("arena/foundry.goose\0");
    includeFile("arena/annex.goose\0");
    includeFile("arena/baths.goose\0");
    includeFile("engine/fluids.goose\0");
    includeFile("engine/fur.goose\0");
    includeFile("engine/phase_change.goose\0");
    includeFile("engine/snow.goose\0");
    includeFile("engine/shore.goose\0");
    includeFile("engine/runoff.goose\0");
    includeFile("engine/hydrology.goose\0");
    includeFile("engine/storm.goose\0");
    includeFile("engine/ecology.goose\0");
    includeFile("arena/woodland.goose\0");
    includeFile("arena/hares.goose\0");
    includeFile("engine/portals.goose\0");
    includeFile("arena/gates.goose\0");
    includeFile("engine/rig.goose\0");
    includeFile("engine/skin_visibility.goose\0");
    includeFile("engine/terrain_follow.goose\0");
    includeFile("engine/skinning.goose\0");
    includeFile("arena/bird_pose.goose\0");
    includeFile("arena/garden.goose\0");
    includeFile("arena/circus.goose\0");
    includeFile("engine/film_flow.goose\0");
    includeFile("arena/procession.goose\0");
    includeFile("arena/visitors.goose\0");
    includeFile("arena/districts.goose\0");
    includeFile("arena/inscriptions.goose\0");
    includeFile("arena/forge_detail.goose\0");
    includeFile("engine/metrics.goose\0");
    includeFile("arena/goose.goose\0");
    includeFile("arena/pelican.goose\0");

    if game{
        includeFile("arena/main.goose\0");
    }else{includeFile("tests/oracles.goose\0");includeFile("tests/hydrology.goose\0");includeFile("tests/narration.goose\0");includeFile("tests/pacing.goose\0");includeFile("tests/story.goose\0");includeFile("tests/arsenal.goose\0");includeFile("tests/flock.goose\0");includeFile("tests/encounter.goose\0");includeFile("tests/audio.goose\0");includeFile("tests/physics.goose\0");}
    if fclose(out)!=0 {finish(8);}
    args[0]=strptr("toolchain/fried-goose\0");
    args[1]=strptr("--threads\0");args[2]=strptr("1\0");
    args[3]=strptr("--emit-native-obj\0");args[4]=strptr(obj);args[5]=strptr(source);args[6]=0;
    run();
    args[0]=strptr("/usr/bin/gcc\0");args[1]=strptr("-no-pie\0");args[2]=strptr(obj);
    args[3]=strptr("-o\0");args[4]=strptr(exe);args[5]=strptr("-lvulkan\0");
    args[6]=strptr("-lX11\0");args[7]=strptr("-lm\0");args[8]=strptr("-lXrandr\0");args[9]=strptr("-lasound\0");args[10]=strptr("-lXext\0");args[11]=0;
    run();
    embedNarration(exe);
}
fn main(){
    buildOne("build/arena.goose\0","build/game.o\0","FriedGooseArena\0",true);
    buildOne("build/physics.goose\0","build/physics.o\0","build/physics\0",false);
    args[0]=strptr("build/physics\0");args[1]=0;
    run();
    finish(0);
}
extern fn ftell(file:i64)->i64;
var tracks:i64[54];
fn addVoice(index:i64,path:const u8[:]){
    let f=fopen(strptr(path),strptr("rb\0"));
    if f==0{puts(strptr(path));finish(33);}
    let ptr=unsafe_c_bits(unsafe_c_address<c_ptr<u8>>(chunk[0])) as i64;
    if fread(ptr,1,44,f)!=44 || chunk[0]!=82 || chunk[20]!=1 || chunk[22]!=1 || chunk[24]!=34 || chunk[25]!=86 || chunk[34]!=16 || chunk[36]!=100{finish(34);}
    tracks[index]=ftell(out);
    while true{
        let n=fread(ptr,1,16384,f);
        if n==0{break;}
        if fwrite(ptr,1,n,out)!=n{finish(35);}
    }
    if ferror(f)!=0 || fclose(f)!=0{finish(36);}
}
fn embedNarration(exe:const u8[:]){
    out=fopen(strptr(exe),strptr("ab\0"));if out==0{finish(37);}
    addVoice(0,"audio/en/line0.wav\0");
    addVoice(1,"audio/en/line1.wav\0");
    addVoice(2,"audio/en/line2.wav\0");
    addVoice(3,"audio/en/line3.wav\0");
    addVoice(4,"audio/en/line4.wav\0");
    addVoice(5,"audio/en/line5.wav\0");
    addVoice(6,"audio/en/line6.wav\0");
    addVoice(7,"audio/en/line7.wav\0");
    addVoice(8,"audio/en/line8.wav\0");
    addVoice(9,"audio/en/line9.wav\0");
    addVoice(10,"audio/en/line10.wav\0");
    addVoice(11,"audio/en/line11.wav\0");
    addVoice(12,"audio/en/line12.wav\0");
    addVoice(13,"audio/en/line13.wav\0");
    addVoice(14,"audio/en/line14.wav\0");
    addVoice(15,"audio/en/canopy.wav\0");
    addVoice(16,"audio/en/whisper.wav\0");
    addVoice(17,"audio/en/oracles/0.wav\0");
    addVoice(18,"audio/en/oracles/1.wav\0");
    addVoice(19,"audio/en/oracles/2.wav\0");
    addVoice(20,"audio/en/oracles/3.wav\0");
    addVoice(21,"audio/en/oracles/4.wav\0");
    addVoice(22,"audio/en/oracles/5.wav\0");
    addVoice(23,"audio/en/oracles/6.wav\0");
    addVoice(24,"audio/en/oracles/7.wav\0");
    addVoice(25,"audio/en/oracles/8.wav\0");
    addVoice(26,"audio/en/oracles/9.wav\0");
    addVoice(27,"audio/en/oracles/10.wav\0");
    addVoice(28,"audio/en/oracles/11.wav\0");
    addVoice(29,"audio/en/oracles/12.wav\0");
    addVoice(30,"audio/en/oracles/13.wav\0");
    addVoice(31,"audio/en/oracles/14.wav\0");
    addVoice(32,"audio/en/oracles/15.wav\0");
    addVoice(33,"audio/en/oracles/16.wav\0");
    addVoice(34,"audio/en/oracles/17.wav\0");
    addVoice(35,"audio/en/oracles/18.wav\0");
    addVoice(36,"audio/en/oracles/19.wav\0");
    addVoice(37,"audio/en/oracles/20.wav\0");
    addVoice(38,"audio/en/oracles/21.wav\0");
    addVoice(39,"audio/en/oracles/22.wav\0");
    addVoice(40,"audio/en/oracles/23.wav\0");
    addVoice(41,"audio/en/oracles/24.wav\0");
    addVoice(42,"audio/en/oracles/25.wav\0");
    addVoice(43,"audio/en/oracles/26.wav\0");
    addVoice(44,"audio/en/oracles/27.wav\0");
    addVoice(45,"audio/en/oracles/28.wav\0");
    addVoice(46,"audio/en/oracles/29.wav\0");
    addVoice(47,"audio/en/oracles/30.wav\0");
    addVoice(48,"audio/en/oracles/31.wav\0");
    addVoice(49,"audio/en/oracles/32.wav\0");
    addVoice(50,"audio/en/oracles/33.wav\0");
    addVoice(51,"audio/en/oracles/34.wav\0");
    tracks[52]=ftell(out);tracks[53]=0x475343564f494345;
    if fwrite(unsafe_c_bits(unsafe_c_address<c_ptr<i64>>(tracks[0])) as i64,8,54,out)!=54 || fclose(out)!=0{finish(38);}
}
