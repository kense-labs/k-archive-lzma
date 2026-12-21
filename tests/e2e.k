import std;
import archive_lzma from "..";

fn main() {
    var hdr = archive_lzma::LzmaHeader { .. };
    // Default LZMA props 0x5d (93 => lc=3, lp=0, pb=2), dict=65536 (0x00010000), unpacked=128
    let good: u8[16] = [93, 0, 0, 1, 0, 128, 0, 0, 0, 0, 0, 0, 0, 1, 2, 3];
    assert(archive_lzma::decode_bytes(good, 256, hdr) == 0);
    assert(hdr.lc == 3 && hdr.lp == 0 && hdr.pb == 2 && hdr.dict_size == 65536 && hdr.unpacked_size == 128 && hdr.payload_bytes == 3);

    // Invalid props >= 225 rejected
    var bad_p = good;
    bad_p[0] = 225;
    let rc_p = archive_lzma::decode_bytes(bad_p, 256, hdr);
    assert(rc_p == 2 && archive_lzma::lzma_diagnostic(rc_p) == "invalid_props");

    // Output budget exceeded rejected
    assert(archive_lzma::decode_bytes(good, 64, hdr) == 4);

    // Truncated header, invalid dict_size & diagnostics
    let short_h: u8[4] = [93, 0, 0, 1];
    assert(archive_lzma::decode_bytes(short_h, 256, hdr) == 1);
    var bad_d = good;
    bad_d[3] = 0;
    assert(archive_lzma::decode_bytes(bad_d, 256, hdr) == 3);
    assert(archive_lzma::lzma_diagnostic(3) == "invalid_dict_size");
    assert(archive_lzma::lzma_diagnostic(4) == "budget_exceeded");

    // encode_props, encode_header, validate_header, is_unknown_size
    var p: u8 = 0;
    assert(archive_lzma::encode_props(3, 0, 2, p) == 0 && p == 93);
    assert(archive_lzma::encode_props(9, 0, 0, p) == 2);
    var enc: u8[13] = [0; 13];
    let h_in = archive_lzma::LzmaHeader { lc: 3, lp: 0, pb: 2, dict_size: 65536, unpacked_size: 128, payload_bytes: 0 };
    assert(archive_lzma::encode_header(h_in, enc) == 0);
    assert(archive_lzma::validate_header(enc, 256) == 0);
    assert(archive_lzma::decode_bytes(enc, 256, hdr) == 0);
    assert(hdr.lc == 3 && hdr.lp == 0 && hdr.pb == 2 && hdr.dict_size == 65536 && hdr.unpacked_size == 128);
    assert(!archive_lzma::is_unknown_size(enc));
    let unk: u8[13] = [93, 0, 0, 1, 0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff];
    assert(archive_lzma::is_unknown_size(unk));
    print("E2E OK");
}
