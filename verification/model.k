import std;
import digest_xxhash from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let sizes = [0, 1, 3, 7, 15, 16, 17, 31, 32, 63, 64, 65, 127, 135, 136, 137, 271, 272, 1023, 1024, 1025, 2048, 2049, 3073, 4096, 5000];
    let vectors: u8[4][26] = [
        [2, 204, 93, 5],
        [207, 101, 176, 62],
        [102, 62, 154, 85],
        [167, 67, 54, 220],
        [87, 192, 30, 206],
        [183, 40, 55, 244],
        [124, 119, 173, 194],
        [239, 36, 247, 9],
        [131, 7, 65, 193],
        [76, 128, 116, 123],
        [49, 18, 4, 53],
        [164, 218, 120, 164],
        [240, 122, 27, 139],
        [184, 175, 8, 39],
        [7, 229, 19, 32],
        [214, 81, 149, 158],
        [251, 172, 226, 243],
        [229, 180, 82, 164],
        [204, 102, 77, 2],
        [105, 221, 124, 126],
        [214, 161, 24, 138],
        [100, 168, 228, 37],
        [101, 36, 220, 245],
        [207, 155, 73, 249],
        [104, 213, 76, 108],
        [68, 159, 128, 224],
    ];
    var s: u8[5000] = [0; 5000]; for j in 5000 { s[j] = (j % 251) as u8; }
    for i in 26 * 2 { let j = i / 2; let length = sizes[j]; var want = vectors[j];
        if i % 2 != 0 { want[0] ^= 1; }
        let result = digest_xxhash::xxh32(s[..length]);
        var h = digest_xxhash::State { .. }; digest_xxhash::update_hash(h, s[..length / 2]); digest_xxhash::update_hash(h, s[length / 2..length]);
        let parts = digest_xxhash::finish(h);
        law(i, i % 2 == 0, result[..] == want[..], parts[..] == vectors[j][..]); }
    var hs = digest_xxhash::xxh32_init(42);
    digest_xxhash::update_hash(hs, "abc");
    let s1 = digest_xxhash::finish_u32(hs);
    digest_xxhash::xxh32_reset(hs, 0);
    digest_xxhash::update_hash(hs, "abc");
    law(52, true, s1 == digest_xxhash::xxh32_u32("abc", 42) && digest_xxhash::finish_u32(hs) == 0x32d153ff, digest_xxhash::xxh64_u64("abc", 0) == 0x44bc2cf5ad770999);
}
