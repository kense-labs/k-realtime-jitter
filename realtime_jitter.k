namespace realtime_jitter;
import std;
import .internal.realtime_jitter_core;

struct JitterBuffer {
    capacity:         i64      = 8,
    next_play:        i64      = 0,
    present:          bool[16] = [false; 16],
    seqs:             i64[16]  = [0; 16],
    buffered:         i64      = 0,
    dropped_late:     i64      = 0,
    dropped_dup:      i64      = 0,
    dropped_overflow: i64      = 0,
}

struct InsertResult {
    ok:        bool = false,
    rc:        i64  = 0,
    released:  i64  = 0,
    next_play: i64  = 0,
    buffered:  i64  = 0,
}

inline fn new_buffer(capacity: i64, start_seq: i64) -> JitterBuffer {
    var cap = if capacity < 1 { 1 } else if capacity > 16 { 16 } else { capacity };
    return JitterBuffer { capacity: cap, next_play: start_seq, .. };
}

inline fn jitter_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "late_packet_dropped"; }
    if rc == 2 { return "duplicate_packet_dropped"; }
    if rc == 3 { return "jitter_buffer_window_overflow_dropped"; }
    return "unknown_jitter_error";
}

inline fn insert_packet(jb: JitterBuffer&, seq: i64) -> InsertResult {
    if seq < jb.next_play {
        jb.dropped_late += 1;
        return InsertResult { ok: false, rc: 1, next_play: jb.next_play, buffered: jb.buffered, .. };
    }
    let offset = seq - jb.next_play;
    if offset >= jb.capacity {
        jb.dropped_overflow += 1;
        return InsertResult { ok: false, rc: 3, next_play: jb.next_play, buffered: jb.buffered, .. };
    }
    let slot = realtime_jitter_core::slot_of(seq, jb.capacity);
    if jb.present[(slot) & 15] && jb.seqs[(slot) & 15] == seq {
        jb.dropped_dup += 1;
        return InsertResult { ok: false, rc: 2, next_play: jb.next_play, buffered: jb.buffered, .. };
    }
    jb.present[(slot) & 15] = true;
    jb.seqs[(slot) & 15] = seq;
    jb.buffered += 1;

    var rel: i64 = 0;
    while jb.buffered > 0 {
        let ps = realtime_jitter_core::slot_of(jb.next_play, jb.capacity);
        if !jb.present[(ps) & 15] || jb.seqs[(ps) & 15] != jb.next_play { break; }
        jb.present[(ps) & 15] = false;
        jb.buffered -= 1;
        jb.next_play += 1;
        rel += 1;
    }
    return InsertResult { ok: true, rc: 0, released: rel, next_play: jb.next_play, buffered: jb.buffered };
}
