import std;
import proc_capture from "..";
import os;
fn run(mode: const u8[:], limit: i64, timeout: i64, expected: i64) {
    var c = proc_capture::Child { .. }; let cmd = str("k\x00run\x00tests/child.k\x00--\x00", mode, "\x00\x00");
    assert(proc_capture::argv_valid(cmd) && !proc_capture::is_running(c) && !proc_capture::is_closed(c));
    assert(proc_capture::start(cmd, "", c) && proc_capture::is_running(c) && !proc_capture::start(cmd, "", c)); let id = c.id;
    var out = str("o"); var err = str("e");
    assert(proc_capture::collect_output(c, limit, timeout, out, err) == expected && c.id == 0 && proc_capture::is_closed(c) && !proc_capture::is_running(c) && proc_poll(id, 0) == -1);
    assert(proc_capture::collect_output(c, limit, timeout, out, err) == 1 && !proc_capture::finish(c, true));
    if expected != 0 { assert(out[..] == "o" && err[..] == "e"); }
    else if mode == "fail" { assert(proc_capture::exit_status(c) == 17 && err[..] == "efailed"); }
    else if mode == "flood" { assert(proc_capture::exit_status(c) == 0 && out.len == 100001 && err.len == 100001); }
    else { assert(out[..] == "oA\x00" && err[..] == "ebc" && proc_capture::exit_status(c) == 0); }
}
fn main() {
    assert(proc_capture::capture_diagnostic(3) == "timeout");
    assert(!proc_capture::argv_valid("bad"));
    run("small", 4, 5000, 0); run("flood", 200000, 10000, 0); run("flood", 2048, 5000, 2); run("fail", 6, 5000, 0); run("sleep", 100, 30, 3); run("small", -1, 10, 1); run("small", 4, 5000, 0);
    var out2 = str(""); var err2 = str(""); var st: i32 = -1;
    assert(proc_capture::capture_run("k\x00run\x00tests/child.k\x00--\x00small\x00\x00", "", 4, 5000, out2, err2, st) == 0 && st == 0 && out2[..] == "A\x00" && err2[..] == "bc");
    print("E2E OK");
}
