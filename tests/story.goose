fn testStory(){
    bench=1;bossOnly=false;beginFilm(1);filmPreview=true;
    filmTime=3.0;filmCamera();if eyeY<24.0 || nightmare!=0.0{finish(123);}
    filmTime=14.0;filmCamera();if nightmare<0.5{finish(124);}
    filmTime=23.0;filmCamera();if eyeY>12.0{finish(125);}
    filmTime=42.01;filmCamera();if page!=0 || !active || film!=0 || bossLive{finish(126);}
    beginFilm(2);filmTime=9.0;filmCamera();if eyeY<24.0{finish(127);}
    keyAction(9);if page!=7 || film!=0{finish(128);}
    beginFilm(3);filmTime=12.0;filmCamera();if eyeY>2.0{finish(129);}
    keyAction(65);if page!=6 || film!=0{finish(130);}
    beginFilm(1);keyAction(36);if page!=0 || film!=0 || !active{finish(131);}
    filmPreview=false;
    puts(cs("PASS timed prologue, both outcomes and three skip keys\0"));
}
