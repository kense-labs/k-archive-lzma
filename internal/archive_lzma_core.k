namespace archive_lzma_core;

import std;

inline fn read_le32(b: const u8[:], off: i64) -> i64 {
    return b[off]
        | ((b[off + 1] as i64) << 8)
        | ((b[off + 2] as i64) << 16)
        | ((b[off + 3] as i64) << 24);
}

inline fn decode_props(p: i64) -> i64, i64, i64 {
    let pb = p / 45;
    let rem = p % 45;
    let lp = rem / 9;
    let lc = rem % 9;
    return lc, lp, pb;
}
