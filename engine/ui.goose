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
// Convex trapezoids in UI coordinates, including slanted display lettering.
fn ribbon(a:i64,b:i64,c:i64,d:i64,top:i64,bottom:i64,col:i64){
    ink(col);
    let u=(a as f64)/800.0-1.0;let v=(b as f64)/800.0-1.0;
    let s=(c as f64)/800.0-1.0;let t=(d as f64)/800.0-1.0;
    let y=(top as f64)/450.0-1.0;let z=(bottom as f64)/450.0-1.0;
    point(u,y,0.0,0.0,0.0,1.0);point(v,y,0.0,0.0,0.0,1.0);point(s,z,0.0,0.0,0.0,1.0);
    point(s,z,0.0,0.0,0.0,1.0);point(t,z,0.0,0.0,0.0,1.0);point(v,y,0.0,0.0,0.0,1.0);
}
fn strokeAt(x:i64,y:i64,a:i64,b:i64,c:i64,d:i64,h:i64,k:i64,color:i64){
    ribbon(x+a+11-h/8,x+b+11-h/8,x+c+11-k/8,x+d+11-k/8,y+h,y+k,color);
}
fn displayLetter(x:i64,y:i64,ch:i64,col:i64){
    if ch==73 {strokeAt(x,y,0,24,0,24,0,84,col);return;}
    if ch==69 || ch==70 {
        strokeAt(x,y,0,20,0,20,0,84,col);strokeAt(x,y,20,66,20,61,0,16,col);
        strokeAt(x,y,20,57,20,52,33,49,col);
        if ch==69 {strokeAt(x,y,20,64,20,59,68,84,col);}
        return;
    }
    if ch==83{
        strokeAt(x,y,13,66,0,62,0,16,col);
        strokeAt(x,y,0,20,0,20,16,34,col);
        strokeAt(x,y,0,50,12,64,34,50,col);
        strokeAt(x,y,44,64,44,64,50,68,col);
        strokeAt(x,y,3,64,0,51,68,84,col);
        return;
    }
    if ch==82 || ch==68{
        strokeAt(x,y,0,20,0,20,0,84,col);
        strokeAt(x,y,20,52,20,67,0,16,col);
        if ch==82{
            strokeAt(x,y,47,67,47,67,16,43,col);
            strokeAt(x,y,20,67,20,49,43,57,col);
            strokeAt(x,y,26,50,44,70,56,84,col);
        }else{
            strokeAt(x,y,47,67,47,67,16,68,col);
            strokeAt(x,y,20,67,20,52,68,84,col);
        }
        return;
    }
    strokeAt(x,y,14,55,0,69,0,16,col);
    strokeAt(x,y,0,20,0,20,16,68,col);
    strokeAt(x,y,0,69,14,55,68,84,col);
    if ch==71{
        strokeAt(x,y,49,69,49,69,16,25,col);
        strokeAt(x,y,31,69,31,69,35,49,col);strokeAt(x,y,49,69,49,69,49,68,col);
    }else{strokeAt(x,y,49,69,49,69,16,68,col);}
}
fn displayWord(x:i64,y:i64,s:const u8[:],col:i64,spacing:i64){
    var p=x;var i:i64=0;
    while i<s.len{
        let ch=s[i] as i64;displayLetter(p,y,ch,col);
        if ch==73{p+=25;}else{p+=69;}p+=spacing;i+=1;
    }
}
