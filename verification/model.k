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
                    let expected = p_i < 3 && dict_ok == 1 && (out_sz as i64) <= budget;
                    var hdr = archive_lzma::LzmaHeader { .. };
                    let rc = archive_lzma::decode_bytes(buf, budget, hdr);
                    let actual = rc == 0;
                    let post = if expected {
                        hdr.unpacked_size == (out_sz as i64) && hdr.dict_size == 4096
                    } else {
                        hdr.dict_size == 0 && rc != 0
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}
