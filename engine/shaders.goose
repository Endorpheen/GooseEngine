// Direct SPIR-V 1.0 lowering for two graphics stages.
// Locations 0/1/2 carry world coordinates, lit albedo and texture coordinates.
var words:i64=0;
var codeBase:i64=0;
fn word(v:i64){put(codeBase+4*words,v);words+=1;}
fn op(n:i64,id:i64){word(n*65536+id);}
fn location(id:i64,slot:i64){op(4,71);word(id);word(30);word(slot);}
fn variable(id:i64,storage:i64){
    op(4,59);word(5+storage);word(id);word(storage);
}
fn load4(id:i64,source:i64){op(4,61);word(4);word(id);word(source);}
fn save4(dest:i64,value:i64){op(3,62);word(dest);word(value);}
fn scalar(id:i64,bits:i64){op(4,43);word(3);word(id);word(bits);}
fn arithmetic(ins:i64,id:i64,a:i64,b:i64){
    op(5,ins);word(3);word(id);word(a);word(b);
}
fn unary(ins:i64,id:i64,a:i64){
    op(6,12);word(3);word(id);word(9);word(ins);word(a);
}
fn channel(id:i64,k:i64){
    op(5,81);word(3);word(id);word(22);word(k);
}
fn shader(vertex:bool)->i64 {
    codeBase=record(0);
    cursor+=2048;
    words=0;
    word(0x07230203);word(65536);word(0);word(64);word(0);
    op(2,17);word(1);
    op(6,11);word(9);word(0x4c534c47);word(0x6474732e);word(0x3035342e);word(0);
    op(3,14);word(0);word(1);
    if vertex {op(11,15);word(0);} else {op(8,15);word(4);}
    word(10);word(0x6e69616d);word(0);
    word(11);word(12);word(13);
    if vertex {word(14);word(15);word(16);} else {op(3,16);word(10);word(7);}
    location(11,0);location(12,1);
    if vertex {
        location(13,2);
        op(4,71);word(14);word(11);word(0);
        location(15,0);location(16,1);
        op(3,71);word(38);word(2);
        var j:i64=0;
        while j<4 {op(5,72);word(38);word(j);word(35);word(16*j);j+=1;}
    } else {location(13,0);}
    op(2,19);word(1);
    op(3,33);word(2);word(1);
    op(3,22);word(3);word(32);
    op(4,23);word(4);word(3);word(4);
    op(4,32);word(6);word(1);word(4);
    op(4,32);word(8);word(3);word(4);
    variable(11,1);variable(12,1);
    if vertex {
        variable(13,1);variable(14,3);variable(15,3);variable(16,3);
        op(6,30);word(38);word(4);word(4);word(4);word(4);
        op(4,32);word(39);word(9);word(38);
        op(4,32);word(40);word(9);word(4);
        op(4,59);word(39);word(41);word(9);
        op(4,21);word(42);word(32);word(0);
        var k:i64=0;
        while k<4 {op(4,43);word(42);word(43+k);word(k);k+=1;}
    } else {
        variable(13,3);
        scalar(17,0x414fd639);scalar(18,0x429c774c);scalar(19,0x462aaa00);
        scalar(20,0x3f800000);
    }
    op(5,54);word(1);word(10);word(0);word(2);
    op(2,248);word(30);
    load4(21,11);load4(22,12);
    if vertex {
        var row:i64=0;
        while row<4 {
            op(5,65);word(40);word(47+row);word(41);word(43+row);
            load4(51+row,47+row);
            op(5,148);word(3);word(55+row);word(51+row);word(21);
            row+=1;
        }
        op(7,80);word(4);word(59);word(55);word(56);word(57);word(58);
        load4(23,13);save4(14,59);save4(15,22);save4(16,23);
    } else {
        // Quantized UV hash produces perspective-correct, repeating mineral grain.
        channel(23,0);channel(24,1);channel(25,2);
        unary(8,26,23);unary(8,27,24);
        arithmetic(133,28,26,17);arithmetic(133,29,27,18);
        arithmetic(129,31,28,29);unary(13,32,31);
        arithmetic(133,33,32,19);unary(10,34,33);
        arithmetic(133,35,34,25);arithmetic(131,36,20,35);
        op(5,142);word(4);word(37);word(21);word(36);
        save4(13,37);
    }
    op(1,253);op(1,56);
    let info=record(16);
    wide(info+24,words*4);linkAt(info+32,codeBase);
    let out=record(0);
    check(vkCreateShaderModule(device,addr(info),0,addr(out)));
    return read64(out);
}
