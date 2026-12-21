namespace datafile_sqlitefile;

import std;
import .internal.datafile_sqlitefile_core;

struct SqliteHeader {
    ok:          bool = false,
    rc:          i64  = 0,
    page_size:   i64  = 0,
    write_ver:   i64  = 0,
    read_ver:    i64  = 0,
    last_offset: i64  = 0,
}

inline fn sqlitefile_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "truncated_sqlite_header"; }
    if rc == 2 { return "invalid_sqlite_magic"; }
    if rc == 3 { return "invalid_sqlite_page_size"; }
    return "unsupported_sqlite_format_version";
}

inline fn read_header(hdr: const u8[:]) -> SqliteHeader {
    if hdr.len < 20 {
        return SqliteHeader { ok: false, rc: 1, last_offset: hdr.len, .. };
    }
    if !datafile_sqlitefile_core::check_magic(hdr) {
        return SqliteHeader { ok: false, rc: 2, last_offset: 0, .. };
    }
    var page_size = datafile_sqlitefile_core::be_u16(hdr, 16);
    if page_size == 1 { page_size = 65536; }
    if !datafile_sqlitefile_core::is_pow2_page(page_size) {
        return SqliteHeader { ok: false, rc: 3, last_offset: 16, .. };
    }
    let wv = hdr[18] as i64;
    let rv = hdr[19] as i64;
    if (((wv - 1) | (rv - 1)) as! u64) > 1 {
        return SqliteHeader { ok: false, rc: 4, last_offset: 18, .. };
    }
    return SqliteHeader { ok: true, rc: 0, page_size: page_size, write_ver: wv, read_ver: rv, last_offset: 20 };
}
