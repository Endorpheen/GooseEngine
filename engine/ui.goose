// Vectorized bitmap lettering, emitted as merged horizontal spans.
var glyph:i64[128];
fn fontInit(){
    glyph[65]=0x0e11111f111111;glyph[66]=0x1e11111e11111e;glyph[67]=0x0f10101010100f;
    glyph[68]=0x1e11111111111e;glyph[69]=0x1f10101e10101f;glyph[70]=0x1f10101e101010;
    glyph[71]=0x0f10101711110f;glyph[72]=0x1111111f111111;glyph[73]=0x1f04040404041f;
    glyph[74]=0x0702020202120c;glyph[75]=0x11121418141211;glyph[76]=0x1010101010101f;
    glyph[77]=0x111b1515111111;glyph[78]=0x11191515131111;glyph[79]=0x0e11111111110e;
    glyph[80]=0x1e11111e101010;glyph[81]=0x0e11111115120d;glyph[82]=0x1e11111e141211;
    glyph[83]=0x0f10100e01011e;glyph[84]=0x1f040404040404;glyph[85]=0x1111111111110e;
    glyph[86]=0x11111111110a04;glyph[87]=0x1111111515150a;glyph[88]=0x11110a040a1111;
    glyph[89]=0x11110a04040404;glyph[90]=0x1f01020408101f;
    glyph[48]=0x0e11131519110e;glyph[49]=0x040c040404040e;glyph[50]=0x1e01010e10101f;
    glyph[51]=0x1e01010e01011e;glyph[52]=0x02060a121f0202;glyph[53]=0x1f10101e01011e;
    glyph[54]=0x0e10101e11110e;glyph[55]=0x1f010204080808;glyph[56]=0x0e11110e11110e;
    glyph[57]=0x0e11110f01010e;glyph[45]=0x0000001f000000;glyph[46]=0x00000000000606;
    glyph[47]=0x01010204081010;glyph[60]=0x01020408040201;glyph[62]=0x10080402040810;
    glyph[43]=0x0004041f040400;glyph[58]=0x00040000000400;
}
fn ink(rgb:i64){material(((rgb>>16)&255) as f64/255.0,((rgb>>8)&255) as f64/255.0,(rgb&255) as f64/255.0,0.0);}
fn rect(x:i64,y:i64,w:i64,h:i64,color:i64){
    if w<1 || h<1{return;}
    ink(color);
    let a=(x as f64)/800.0-1.0;let b=(y as f64)/450.0-1.0;
    let c=((x+w) as f64)/800.0-1.0;let d=((y+h) as f64)/450.0-1.0;
    point(a,b,0.0,0.0,0.0,1.0);point(c,b,0.0,0.0,0.0,1.0);point(a,d,0.0,0.0,0.0,1.0);
    point(c,b,0.0,0.0,0.0,1.0);point(a,d,0.0,0.0,0.0,1.0);point(c,d,0.0,0.0,0.0,1.0);
}
fn letter(x:i64,y:i64,ch:i64,size:i64,color:i64){
    let shape=glyph[ch];
    var row:i64=0;
    while row<7{
        let bits=(shape>>((6-row)*8))&31;
        var col:i64=0;
        while col<5{
            let start=col;
            while col<5 && (bits&(16>>col))!=0 {col+=1;}
            if col>start{rect(x+start*size,y+row*size,(col-start)*size,size,color);}
            col+=1;
        }
        row+=1;
    }
}
fn labelAt(x:i64,y:i64,s:const u8[:],size:i64,color:i64){
    var i:i64=0;
    while i<s.len{letter(x+i*size*6,y,s[i] as i64,size,color);i+=1;}
}
fn number(x:i64,y:i64,value:i64,size:i64,color:i64){
    var v=value;var pos=x;
    while true {letter(pos,y,48+v%10,size,color);v/=10;if v==0{break;}pos-=size*6;}
}
fn meter(x:i64,y:i64,w:i64,n:i64,max:i64,color:i64){
    rect(x,y,w,6,0x443740);rect(x,y,w*n/max,6,color);
}
