namespace archive_lzma_core;

import std;

inline fn read_le32(b: const u8[:], off: i64) -> i64 {
    return b[off]
        | ((b[off + 1] as i64) << 8)
        | ((b[off + 2] as i64) << 16)
        | ((b[off + 3] as i64) << 24);
}

inline fn write_le32(b: u8[:], off: i64, v: i64) {
    b[off] = (v & 0xff) as! u8;
    b[off + 1] = ((v >> 8) & 0xff) as! u8;
    b[off + 2] = ((v >> 16) & 0xff) as! u8;
    b[off + 3] = ((v >> 24) & 0xff) as! u8;
}

inline fn decode_props(p: i64) -> i64, i64, i64 {
    let pb = p / 45;
    let rem = p - pb * 45;
    let lp = rem / 9;
    let lc = rem - lp * 9;
    return lc, lp, pb;
}
