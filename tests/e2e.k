import std;
import digest_xxhash from "..";

fn main() {
    let a = digest_xxhash::xxh32(""); let b = digest_xxhash::xxh32("abc");
    let empty: u8[4] = [2, 204, 93, 5]; let abc: u8[4] = [50, 209, 83, 255];
    assert(a[..] == empty[..] && b[..] == abc[..]);
    var h = digest_xxhash::State { .. }; digest_xxhash::update_hash(h, "a"); digest_xxhash::update_hash(h, "bc");
    let c = digest_xxhash::finish(h); assert(c[..] == abc[..]);
    let long_h = digest_xxhash::xxh32("0123456789abcdef0123");
    var hl = digest_xxhash::State { .. }; digest_xxhash::update_hash(hl, "0123456789abcdef0123");
    let long_h2 = digest_xxhash::finish(hl); assert(long_h[..] == long_h2[..]);
    var big40 = str(""); for i in 40 { big40.push((i % 251) as u8); }
    let x1 = digest_xxhash::xxh32(big40);
    var hx = digest_xxhash::State { .. }; digest_xxhash::update_hash(hx, big40[..5]); digest_xxhash::update_hash(hx, big40[5..]);
    assert(x1[..] == digest_xxhash::finish(hx)[..]);
    assert(digest_xxhash::xxh32_u32("", 0) == 0x02cc5d05);
    assert(digest_xxhash::xxh32_u32("abc", 0) == 0x32d153ff);
    var hs = digest_xxhash::xxh32_init(42);
    digest_xxhash::update_hash(hs, "abc");
    let u_seed = digest_xxhash::finish_u32(hs);
    assert(u_seed == digest_xxhash::xxh32_u32("abc", 42));
    digest_xxhash::xxh32_reset(hs, 0);
    digest_xxhash::update_hash(hs, "abc");
    assert(digest_xxhash::finish(hs)[..] == abc[..]);
    assert(digest_xxhash::xxh32_with_seed("abc", 0)[..] == abc[..]);
    assert(digest_xxhash::xxh64_u64("", 0) == 0xef46db3751d8e999);
    assert(digest_xxhash::xxh64_u64("abc", 0) == 0x44bc2cf5ad770999);
    print("E2E OK");
}
