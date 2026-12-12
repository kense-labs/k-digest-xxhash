import std;
import digest_xxhash from "..";

fn main() {
    let a = digest_xxhash::xxh32(""); let b = digest_xxhash::xxh32("abc");
    let empty: u8[4] = [2, 204, 93, 5]; let abc: u8[4] = [50, 209, 83, 255];
    assert(a[..] == empty[..] && b[..] == abc[..]);
    var h = digest_xxhash::State { .. }; digest_xxhash::update_hash(h, "a"); digest_xxhash::update_hash(h, "bc");
    let c = digest_xxhash::finish(h); assert(c[..] == abc[..]);
    print("E2E OK");
}
