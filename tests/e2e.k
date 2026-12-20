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
    print("E2E OK");
}
