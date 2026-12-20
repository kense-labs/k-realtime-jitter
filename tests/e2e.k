import std;
import realtime_jitter from "..";

fn main() {
    // 01: out-of-order seq 11 then in-order seq 10 releases both contiguously
    var jb = realtime_jitter::new_buffer(4, 10);
    let r1 = realtime_jitter::insert_packet(jb, 11);
    assert(r1.ok && r1.released == 0 && r1.buffered == 1 && r1.next_play == 10);
    let r2 = realtime_jitter::insert_packet(jb, 10);
    assert(r2.ok && r2.released == 2 && r2.buffered == 0 && r2.next_play == 12);

    // 02: diagnostics for late, duplicate, overflow drops
    let e1 = realtime_jitter::insert_packet(jb, 11);
    assert(!e1.ok && e1.rc == 1 && realtime_jitter::jitter_diagnostic(e1.rc) == "late_packet_dropped");
    assert(realtime_jitter::insert_packet(jb, 13).ok);
    let e2 = realtime_jitter::insert_packet(jb, 13);
    assert(!e2.ok && e2.rc == 2 && realtime_jitter::jitter_diagnostic(e2.rc) == "duplicate_packet_dropped");
    let e3 = realtime_jitter::insert_packet(jb, 16); // next_play=12, cap=4 -> offset 4 overflow
    assert(!e3.ok && e3.rc == 3 && realtime_jitter::jitter_diagnostic(e3.rc) == "jitter_buffer_window_overflow_dropped");

    // 03: seq 12 drains 12 and 13
    let r3 = realtime_jitter::insert_packet(jb, 12);
    assert(r3.ok && r3.released == 2 && r3.next_play == 14 && r3.buffered == 0);
    // diagnostic coverage
    assert(realtime_jitter::jitter_diagnostic(0) == "ok");
    assert(realtime_jitter::jitter_diagnostic(1) == "late_packet_dropped");
    assert(realtime_jitter::jitter_diagnostic(2) == "duplicate_packet_dropped");
    assert(realtime_jitter::jitter_diagnostic(3) == "jitter_buffer_window_overflow_dropped");
    assert(realtime_jitter::jitter_diagnostic(99) == "unknown_jitter_error");
    assert(realtime_jitter::jitter_diagnostic(-1) == "unknown_jitter_error");
    print("E2E OK");
}
