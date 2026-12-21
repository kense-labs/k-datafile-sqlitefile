namespace datafile_sqlitefile_core;

import std;

inline fn be_u16(b: const u8[:], off: i64) -> i64 {
    return if off >= 0 && off + 1 < b.len { ((b[off] as i64) << 8) | (b[off + 1] as i64) } else { 0 };
}

inline fn is_pow2_page(sz: i64) -> bool {
    return ((sz - 512) as! u64) <= 65024 && (sz & (sz - 1)) == 0;
}

inline fn check_magic(b: const u8[:]) -> bool {
    if b.len < 16 { return false; }
    let w0: u64 = (b[0] as! u64) | ((b[1] as! u64) << 8) | ((b[2] as! u64) << 16) | ((b[3] as! u64) << 24)
        | ((b[4] as! u64) << 32) | ((b[5] as! u64) << 40) | ((b[6] as! u64) << 48) | ((b[7] as! u64) << 56);
    let w1: u64 = (b[8] as! u64) | ((b[9] as! u64) << 8) | ((b[10] as! u64) << 16) | ((b[11] as! u64) << 24)
        | ((b[12] as! u64) << 32) | ((b[13] as! u64) << 40) | ((b[14] as! u64) << 48) | ((b[15] as! u64) << 56);
    return ((w0 ^ 7358993341780611411) | (w1 ^ 14390908035101295)) == 0;
}
