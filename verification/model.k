import std;
import archive_lzma from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for p_i in 4 {
        for dict_ok in 2 {
            for sz_i in 2 {
                for budget_ok in 2 {
                    let props:   u8 = if p_i == 0 { 0 } else if p_i == 1 { 93 } else if p_i == 2 { 224 } else { 225 };
                    let dict_b1: u8 = if dict_ok == 1 { 0x10 } else { 0x04 }; // 4096 vs 1024
                    let out_sz:  u8 = if sz_i == 0 { 32 } else { 100 };
                    let budget = if budget_ok == 1 { 128 } else { 64 };
                    let buf: u8[14] = [props, 0, dict_b1, 0, 0, out_sz, 0, 0, 0, 0, 0, 0, 0, 0xff];
                    let expected = p_i < 3 && dict_ok == 1 && out_sz <= budget;
                    var hdr = archive_lzma::LzmaHeader { .. };
                    let rc = archive_lzma::decode_bytes(buf, budget, hdr);
                    let actual = rc == 0;
                    let post = if expected {
                        hdr.unpacked_size == out_sz && hdr.dict_size == 4096
                    } else {
                        hdr.dict_size == 0 && rc != 0
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
    var enc: u8[13] = [0; 13];
    var dec = archive_lzma::LzmaHeader { .. };
    let h_in = archive_lzma::LzmaHeader { lc: 3, lp: 0, pb: 2, dict_size: 65536, unpacked_size: 128, payload_bytes: 0 };
    let erc = archive_lzma::encode_header(h_in, enc);
    let vrc = archive_lzma::validate_header(enc, 256);
    let drc = archive_lzma::decode_bytes(enc, 256, dec);
    let unk: u8[13] = [93, 0, 0, 1, 0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff];
    let rt_ok = erc == 0 && vrc == 0 && drc == 0 &&
                dec.lc == 3 && dec.lp == 0 && dec.pb == 2 &&
                dec.dict_size == 65536 && dec.unpacked_size == 128 &&
                !archive_lzma::is_unknown_size(enc) && archive_lzma::is_unknown_size(unk);
    law(idx, true, erc == 0 && drc == 0, rt_ok);
}
