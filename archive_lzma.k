namespace archive_lzma;

import std;
import .internal.archive_lzma_core;

struct LzmaHeader {
    lc:            i64 = 0,
    lp:            i64 = 0,
    pb:            i64 = 0,
    dict_size:     i64 = 0,
    unpacked_size: i64 = 0,
    payload_bytes: i64 = 0,
}

inline fn lzma_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "truncated_header"; }
    if rc == 2 { return "invalid_props"; }
    if rc == 3 { return "invalid_dict_size"; }
    return "budget_exceeded";
}

inline fn encode_props(lc: i64, lp: i64, pb: i64, out_props: u8&) -> i64 {
    if lc < 0 || lc > 8 || lp < 0 || lp > 4 || pb < 0 || pb > 4 {
        out_props = 0;
        return 2;
    }
    out_props = (((pb * 5) + lp) * 9 + lc) as! u8;
    return 0;
}

inline fn encode_header(hdr: LzmaHeader, out: u8[:]) -> i64 {
    if out.len < 13 {
        return 1;
    }
    var props: u8 = 0;
    if encode_props(hdr.lc, hdr.lp, hdr.pb, props) != 0 {
        return 2;
    }
    if hdr.dict_size < 4096 || hdr.dict_size > 67108864 {
        return 3;
    }
    if hdr.unpacked_size < 0 {
        return 4;
    }
    out[0] = props;
    archive_lzma_core::write_le32(out, 1, hdr.dict_size);
    archive_lzma_core::write_le32(out, 5, hdr.unpacked_size);
    archive_lzma_core::write_le32(out, 9, 0);
    return 0;
}

inline fn validate_header(src: const u8[:], max_out: i64) -> i64 {
    if src.len < 13 {
        return 1;
    }
    let props = src[0] as i64;
    if props >= 225 {
        return 2;
    }
    let dict_sz = archive_lzma_core::read_le32(src, 1);
    if dict_sz < 4096 || dict_sz > 67108864 {
        return 3;
    }
    let out_sz = archive_lzma_core::read_le32(src, 5);
    let hi_sz = archive_lzma_core::read_le32(src, 9);
    if hi_sz != 0 || out_sz < 0 || out_sz > max_out {
        return 4;
    }
    return 0;
}

inline fn is_unknown_size(src: const u8[:]) -> bool {
    if src.len < 13 {
        return false;
    }
    for i in 5..13 {
        if src[i] != 0xff {
            return false;
        }
    }
    return true;
}

inline fn decode_bytes(src: const u8[:], max_out: i64, out: LzmaHeader&) -> i64 {
    out = LzmaHeader { .. };
    if src.len < 13 {
        return 1;
    }
    let props = src[0] as i64;
    if props >= 225 {
        return 2;
    }
    let lc, lp, pb = archive_lzma_core::decode_props(props);
    let dict_sz = archive_lzma_core::read_le32(src, 1);
    if dict_sz < 4096 || dict_sz > 67108864 {
        return 3;
    }
    let out_sz = archive_lzma_core::read_le32(src, 5);
    let hi_sz = archive_lzma_core::read_le32(src, 9);
    if hi_sz != 0 || out_sz < 0 || out_sz > max_out {
        return 4;
    }
    out = LzmaHeader {
        lc:            lc,
        lp:            lp,
        pb:            pb,
        dict_size:     dict_sz,
        unpacked_size: out_sz,
        payload_bytes: src.len - 13,
    };
    return 0;
}
