import std;
import datafile_sqlitefile from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let m: const u8[:] = "SQLite format 3";
    var idx: i64 = 0;
    let p_his: const u8[4] = [0, 2, 12, 16]; // 0, 512, 3072, 4096
    let wvs:   const u8[2] = [1, 3];
    let badm:  const u8[2] = [0, 1];
    for pi in 0..4 {
        for wi in 0..2 {
            for mi in 0..2 {
                var h: u8[20] = [0; 20];
                for k in 0..15 { h[k] = m[k]; }
                h[15] = badm[mi];
                h[16] = p_his[pi]; h[17] = 0; h[18] = wvs[wi]; h[19] = 1;
                let ps_ok = p_his[pi] == 2 || p_his[pi] == 16;
                let exp = badm[mi] == 0 && ps_ok && wvs[wi] == 1;
                let r = datafile_sqlitefile::read_header(h[..]);
                let post = if exp { r.rc == 0 && r.page_size == (p_his[pi] as i64) * 256 } else { r.rc > 0 };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
