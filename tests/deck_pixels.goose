// Count the test rail's spectral signature in the reflected-light pass.
extern fn fopen(name:i64,mode:i64)->i64;
extern fn fread(data:i64,size:i64,n:i64,stream:i64)->i64;
extern fn fclose(file:i64)->i32;
extern fn getenv(name:i64)->i64;
extern fn printf(fmt:i64,n:i64)->i32;
extern "exit" fn finish(code:i32);
fn address(s:const u8[:])->i64{return unsafe_c_bits(unsafe_c_slice_data<c_ptr<const u8>>(s)) as i64;}
var pixels:u8[16384];
fn main(){
    let path=getenv(address("DECK_IMAGE\0"));if path==0{finish(1);}
    let f=fopen(path,address("rb\0"));if f==0{finish(2);}
    let ptr=unsafe_c_bits(unsafe_c_address<c_ptr<u8>>(pixels[0])) as i64;
    if fread(ptr,1,54,f)!=54 || pixels[0]!=66 || pixels[1]!=77 || pixels[28]!=32{finish(3);}
    var seen:i64=0;var matches:i64=0;var gold:i64=0;
    while true{
        let n=fread(ptr,4,4096,f);if n<=0{break;}
        var i:i64=0;
        while i<n{
            let b=pixels[..][4*i] as i64;let g=pixels[..][4*i+1] as i64;let r=pixels[..][4*i+2] as i64;
            if b>28 && r>28 && b>g*4 && r>g*4 && r<2*b && b<2*r{matches+=1;}
            if r>45 && r>2*b && g>25{gold+=1;}
            seen+=1;i+=1;
        }
    }
    fclose(f);if seen!=1280*720{finish(4);}
    printf(address("Marker pixels %ld\n\0"),matches);printf(address("Warm reflections %ld\n\0"),gold);
    finish(0);
}
