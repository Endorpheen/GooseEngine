fn letterAt(k:i64)->i64 {
    if k>=24 && k<=33{return "QWERTYUIOP"[k-24] as i64;}
    return 0;
}
fn main(){let value=letterAt(26);}
