import std;
import os;
fn main() {
    var mode = str(""); arg(1, mode);
    if mode[..] == "sleep" { sleep_ms(2000); return; }
    if mode[..] == "flood" { for i in 10000 { write_stdout("1234567890"); write_stderr("abcdefghij"); } return; }
    if mode[..] == "fail" { write_stderr("failed"); exit(17); }
    if mode[..] == "small" { write_stdout("A\x00"); write_stderr("bc"); return; }
    write_stdout(mode); write_stderr("!");
}
