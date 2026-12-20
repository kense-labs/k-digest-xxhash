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
    print("E2E OK");
}
