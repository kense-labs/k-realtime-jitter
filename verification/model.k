import std;
import realtime_jitter from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for cap in 2..5 {
        for seq in 8..16 {
            var jb = realtime_jitter::new_buffer(cap, 10);
            let r = realtime_jitter::insert_packet(jb, seq);
            let exp = seq >= 10 && seq < 10 + cap;
            let post = if exp {
                r.rc == 0 && (if seq == 10 { r.released == 1 && jb.next_play == 11 && jb.buffered == 0 } else { r.released == 0 && jb.buffered == 1 })
            } else {
                r.rc != 0 && jb.next_play == 10 && jb.buffered == 0
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
