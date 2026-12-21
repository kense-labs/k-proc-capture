namespace proc_capture;
import std;
import os;

struct Child { id: i64 = 0, status: i32 = -1, closed: bool = false }

inline fn capture_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid handle or option"; }
    if rc == 2 { return "output limit"; }
    if rc == 3 { return "timeout"; }
    return "process I/O error";
}

inline fn argv_valid(argv: const u8[:]) -> bool {
    if argv.len < 3 || argv[0] == 0 || argv[argv.len - 1] != 0 || argv[argv.len - 2] != 0 { return false; }
    for i in 1..argv.len - 1 { if argv[i] == 0 && argv[i - 1] == 0 { return false; } }
    return true;
}

inline fn is_running(child: Child&) -> bool {
    return child.id > 0 && !child.closed;
}

inline fn is_closed(child: Child&) -> bool {
    return child.closed;
}

inline fn exit_status(child: Child&) -> i32 {
    return child.status;
}

// A successful spawn transfers the sole handle to Child.
inline fn start(argv: const u8[:], input: const u8[:], child: Child&) -> bool {
    if child.id != 0 || child.closed || !argv_valid(argv) { return false; }
    let id = proc_spawn_ex(argv, "", "", true, input, true, true); if id <= 0 { return false; } child.id = id; return true;
}

inline fn finish(child: Child&, stop: bool) -> bool {
    if child.id <= 0 || child.closed { return false; }
    if !stop && (proc_poll(child.id, 0) & 4) == 0 { return false; }
    if stop { proc_kill(child.id, 9); }
    child.status = proc_wait(child.id); proc_close(child.id); child.id = 0; child.closed = true; return true;
}

// Budget covers both new streams. Failure consumes a live child but preserves both outputs.
inline fn collect_output(child: Child&, limit: i64, timeout_ms: i64, out: u8[>..]&, err: u8[>..]&) -> i64 {
    if child.id <= 0 || child.closed { return 1; }
    defer { if !child.closed { finish(child, true); } }
    if limit < 0 || timeout_ms < 1 { return 1; }
    let begin = clock_ns(); var stdout = str(""); var stderr = str("");
    loop {
        let elapsed = (clock_ns() - begin) / 1000000; if elapsed >= timeout_ms { return 3; }
        let delay = timeout_ms - elapsed; let flags = proc_poll(child.id, if delay > 5 { 5 } else { delay as i32 }); if flags < 0 { return 4; }
        let a = proc_read_out(child.id, stdout, 8192); let b = proc_read_err(child.id, stderr, 8192);
        if a == -1 || b == -1 { return 4; }
        if stdout.len > limit - stderr.len { return 2; }
        if (flags & 4) != 0 && a == 0 && b == 0 { break; }
    }
    finish(child, false); if child.status < 0 { return 4; }
    out.append(stdout); err.append(stderr); return 0;
}

inline fn capture_run(argv: const u8[:], input: const u8[:], limit: i64, timeout_ms: i64, out: u8[>..]&, err: u8[>..]&, status_out: i32&) -> i64 {
    var c = Child { .. };
    if !start(argv, input, c) { return 1; }
    let rc = collect_output(c, limit, timeout_ms, out, err);
    status_out = c.status;
    return rc;
}
