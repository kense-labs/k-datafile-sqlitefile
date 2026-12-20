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

    let short_h: const u8[4] = [83, 81, 76, 105];
    let b1 = datafile_sqlitefile::read_header(short_h[..]);
    assert(!b1.ok && b1.rc == 1);
    var bad_m = make_hdr(16, 0, 1, 1);
    bad_m[0] = 88;
    let b2 = datafile_sqlitefile::read_header(bad_m[..]);
    assert(!b2.ok && b2.rc == 2);
    let bad_v = make_hdr(16, 0, 3, 1);
    let b4 = datafile_sqlitefile::read_header(bad_v[..]);
    assert(!b4.ok && b4.rc == 4);
    assert(datafile_sqlitefile::sqlitefile_diagnostic(0) == "ok");
    assert(datafile_sqlitefile::sqlitefile_diagnostic(1) == "truncated_sqlite_header");
    assert(datafile_sqlitefile::sqlitefile_diagnostic(2) == "invalid_sqlite_magic");
    assert(datafile_sqlitefile::sqlitefile_diagnostic(4) == "unsupported_sqlite_format_version");
    print("E2E OK");
}
