struct Entry {level:i64}
var entries:Entry[4];
fn main(){
    var view=entries[..];
    view[0].level=7;
}
