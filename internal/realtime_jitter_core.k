namespace realtime_jitter_core;
import std;

inline fn slot_of(seq: i64, cap: i64) -> i64 {
    return seq % cap;
}
