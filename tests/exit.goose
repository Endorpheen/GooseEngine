extern fn puts(p:i64)->i32;
fn main(){
    puts(unsafe_c_bits(unsafe_c_slice_data<c_ptr<const u8>>("OK\0")) as i64);
}
