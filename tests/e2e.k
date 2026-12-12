import std;
import proc_capture from "..";
import os;
fn run(mode: const u8[:], limit: i64, timeout: i64, expected: i64) {
    var c = proc_capture::Child { .. }; let cmd = str("k\x00run\x00tests/child.k\x00--\x00", mode, "\x00\x00");
    assert(proc_capture::start(cmd, "", c) && !proc_capture::start(cmd, "", c)); let id = c.id;
    var out = str("o"); var err = str("e");
    assert(proc_capture::collect_output(c, limit, timeout, out, err) == expected && c.id == 0 && c.closed && proc_poll(id, 0) == -1);
    assert(proc_capture::collect_output(c, limit, timeout, out, err) == 1 && !proc_capture::finish(c, true));
    if expected != 0 { assert(out[..] == "o" && err[..] == "e"); }
    else if mode == "fail" { assert(c.status == 17 && err[..] == "efailed"); }
    else if mode == "flood" { assert(c.status == 0 && out.len == 100001 && err.len == 100001); }
    else { assert(out[..] == "oA\x00" && err[..] == "ebc" && c.status == 0); }
}
fn main() {
    assert(proc_capture::capture_diagnostic(3) == "timeout");
    run("small", 4, 5000, 0); run("flood", 200000, 10000, 0); run("flood", 2048, 5000, 2); run("fail", 6, 5000, 0); run("sleep", 100, 30, 3); run("small", -1, 10, 1); run("small", 4, 5000, 0);
    print("E2E OK");
}
