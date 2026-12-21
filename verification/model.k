import std;
import proc_capture from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
import os;
fn main() {
    let modes = ["a", "abc", "small", "fail"]; let answers = ["a", "abc", "A\x00", ""]; let errors = ["!", "!", "bc", "failed"]; let sizes = [2, 4, 4, 6]; var k = 0;
    for j in 4 { for limit in 8 {
        let cmd = str("k\x00run\x00tests/child.k\x00--\x00", modes[j], "\x00\x00"); var c = proc_capture::Child { .. };
        assert(proc_capture::argv_valid(cmd) && proc_capture::start(cmd, "", c) && proc_capture::is_running(c));
        let id = c.id; var out = str("o"); var err = str("e");
        let rc = proc_capture::collect_output(c, limit, 10000, out, err); let want = limit >= sizes[j];
        var ok = rc == 2 && out[..] == "o" && err[..] == "e";
        if want { let x = str("o", answers[j]); let y = str("e", errors[j]); ok = out[..] == x[..] && err[..] == y[..] && proc_capture::exit_status(c) == (if j == 3 { 17 } else { 0 }); }
        law(k, want, rc == 0, ok && proc_capture::is_closed(c) && !proc_capture::is_running(c) && c.id == 0 && proc_poll(id, 0) == -1 && !proc_capture::finish(c, true)); k += 1;
    } }
}
