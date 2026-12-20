import std;
import datafile_sqlitefile from "..";

fn make_hdr(ps_hi: u8, ps_lo: u8, wv: u8, rv: u8) -> u8[20] {
    var h: u8[20] = [0; 20];
    let m: const u8[:] = "SQLite format 3";
    for i in 0..15 { h[i] = m[i]; }
    h[15] = 0; h[16] = ps_hi; h[17] = ps_lo; h[18] = wv; h[19] = rv;
    return h;
}

fn main() {
    let h = make_hdr(16, 0, 1, 1); // 4096 bytes
    let r = datafile_sqlitefile::read_header(h[..]);
    assert(r.ok && r.page_size == 4096 && r.write_ver == 1 && r.last_offset == 20);

    let bad = make_hdr(12, 0, 1, 1); // 3072 not power of 2
    let rb = datafile_sqlitefile::read_header(bad[..]);
    assert(!rb.ok && rb.rc == 3 && rb.last_offset == 16);
    assert(datafile_sqlitefile::sqlitefile_diagnostic(rb.rc) == "invalid_sqlite_page_size");
    print("E2E OK");
}
