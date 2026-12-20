namespace datafile_sqlitefile_core;

import std;

fn be_u16(b: const u8[:], off: i64) -> i64 {
    return (b[off] as i64) * 256 + (b[off + 1] as i64);
}

fn is_pow2_page(sz: i64) -> bool {
    if sz < 512 || sz > 65536 { return false; }
    return (sz & (sz - 1)) == 0;
}

fn check_magic(b: const u8[:]) -> bool {
    let m: const u8[:] = "SQLite format 3";
    if b.len < 16 { return false; }
    for i in 0..15 {
        if b[i] != m[i] { return false; }
    }
    return b[15] == 0;
}
