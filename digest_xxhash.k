namespace digest_xxhash;

import std;

let P1: u32 = 0x9e3779b1;
let P2: u32 = 0x85ebca77;
let P3: u32 = 0xc2b2ae3d;
let P4: u32 = 0x27d4eb2f;
let P5: u32 = 0x165667b1;
struct State { lanes: u32[4] = [0x24234428, 0x85ebca77, 0, 0x61c8864f], buf: u8[16] = [0; 16], total: i64 = 0, seed: u32 = 0 }

inline fn xxh32_init(seed: u32) -> State {
    return State {
        lanes: [seed + P1 + P2, seed + P2, seed, seed - P1],
        buf: [0; 16],
        total: 0,
        seed: seed,
    };
}

inline fn xxh32_reset(h: State&, seed: u32) {
    h.lanes[0] = seed + P1 + P2;
    h.lanes[1] = seed + P2;
    h.lanes[2] = seed;
    h.lanes[3] = seed - P1;
    h.total = 0;
    h.seed = seed;
}

inline fn word_arr(s: const u8[16]&, i: i64) -> u32 {
    let o = i & 12;
    return (s[o] as u32) | ((s[o + 1] as u32) << 8) | ((s[o + 2] as u32) << 16) | ((s[o + 3] as u32) << 24);
}

inline fn update_slow(h: State&, s: const u8[:]) {
    for c in s { h.buf[h.total & 15] = c; h.total += 1;
        if (h.total & 15) == 0 { for j in 4 { let v = h.lanes[j] + word_arr(h.buf, 4 * j) * P2;
            h.lanes[j] = rotl(v, 13) * P1; } } }
}

fn update_hash(h: State&, s: const u8[:]) {
    var pos: i64 = 0;
    let n = s.len;
    let rem_buf = h.total & 15;
    if rem_buf > 0 && n > 0 {
        let need = 16 - rem_buf;
        let take = if n < need { n } else { need };
        update_slow(h, s[0..take]);
        pos = take;
    }
    if pos >= 0 && pos + 16 <= n {
        var v0 = h.lanes[0]; var v1 = h.lanes[1]; var v2 = h.lanes[2]; var v3 = h.lanes[3];
        while pos >= 0 && pos + 16 <= n {
            let b = s[pos..pos + 16];
            v0 = rotl(v0 + ((b[0] as u32) | ((b[1] as u32) << 8) | ((b[2] as u32) << 16) | ((b[3] as u32) << 24)) * P2, 13) * P1;
            v1 = rotl(v1 + ((b[4] as u32) | ((b[5] as u32) << 8) | ((b[6] as u32) << 16) | ((b[7] as u32) << 24)) * P2, 13) * P1;
            v2 = rotl(v2 + ((b[8] as u32) | ((b[9] as u32) << 8) | ((b[10] as u32) << 16) | ((b[11] as u32) << 24)) * P2, 13) * P1;
            v3 = rotl(v3 + ((b[12] as u32) | ((b[13] as u32) << 8) | ((b[14] as u32) << 16) | ((b[15] as u32) << 24)) * P2, 13) * P1;
            pos += 16;
            h.total += 16;
        }
        h.lanes[0] = v0; h.lanes[1] = v1; h.lanes[2] = v2; h.lanes[3] = v3;
    }
    if pos >= 0 && pos < n { update_slow(h, s[pos..n]); }
}

inline fn finish_u32(h: State&) -> u32 {
    var x = h.seed + P5;
    if h.total >= 16 { x = rotl(h.lanes[0], 1) + rotl(h.lanes[1], 7) + rotl(h.lanes[2], 12) + rotl(h.lanes[3], 18); }
    x += h.total as! u32;
    let n = h.total & 15;
    var i: i64 = 0;
    while i >= 0 && i + 4 <= n { x = rotl(x + word_arr(h.buf, i) * P3, 17) * P4; i += 4; }
    while i >= 0 && i < n { x = rotl(x + (h.buf[i & 15] as u32) * P5, 11) * P1; i += 1; }
    x ^= x >> 15; x *= P2; x ^= x >> 13; x *= P3; x ^= x >> 16;
    return x;
}

inline fn finish(h: State&) -> u8[4] {
    let x = finish_u32(h);
    return [(x >> 24) as! u8, ((x >> 16) & 255) as! u8, ((x >> 8) & 255) as! u8, (x & 255) as! u8];
}

inline fn xxh32_u32(s: const u8[:], seed: u32) -> u32 {
    var h = xxh32_init(seed);
    update_hash(h, s);
    return finish_u32(h);
}

inline fn xxh32_with_seed(s: const u8[:], seed: u32) -> u8[4] {
    var h = xxh32_init(seed);
    update_hash(h, s);
    return finish(h);
}

inline fn xxh32(s: const u8[:]) -> u8[4] { var h = State { .. }; update_hash(h, s); return finish(h); }

let P64_1: u64 = 0x9e3779b185ebca87;
let P64_2: u64 = 0xc2b2ae3d27d4eb4f;
let P64_3: u64 = 0x165667b19e3779f9;
let P64_4: u64 = 0x85ebca77c2b2ae63;
let P64_5: u64 = 0x27d4eb2f165667c5;

inline fn load_le64(s: const u8[:], o: i64) -> u64 {
    return (s[o] as u64)
        | ((s[o + 1] as u64) << 8)
        | ((s[o + 2] as u64) << 16)
        | ((s[o + 3] as u64) << 24)
        | ((s[o + 4] as u64) << 32)
        | ((s[o + 5] as u64) << 40)
        | ((s[o + 6] as u64) << 48)
        | ((s[o + 7] as u64) << 56);
}

inline fn xxh64_round(acc: u64, input: u64) -> u64 {
    return rotl(acc + input * P64_2, 31) * P64_1;
}

inline fn xxh64_merge_round(acc: u64, val: u64) -> u64 {
    return (acc ^ xxh64_round(0, val)) * P64_1 + P64_4;
}

fn xxh64_u64(s: const u8[:], seed: u64) -> u64 {
    let n = s.len;
    var h64: u64 = 0;
    var pos: i64 = 0;
    if n >= 32 {
        var v1 = seed + P64_1 + P64_2;
        var v2 = seed + P64_2;
        var v3 = seed;
        var v4 = seed - P64_1;
        while pos + 32 <= n {
            v1 = xxh64_round(v1, load_le64(s, pos));
            v2 = xxh64_round(v2, load_le64(s, pos + 8));
            v3 = xxh64_round(v3, load_le64(s, pos + 16));
            v4 = xxh64_round(v4, load_le64(s, pos + 24));
            pos += 32;
        }
        h64 = rotl(v1, 1) + rotl(v2, 7) + rotl(v3, 12) + rotl(v4, 18);
        h64 = xxh64_merge_round(h64, v1);
        h64 = xxh64_merge_round(h64, v2);
        h64 = xxh64_merge_round(h64, v3);
        h64 = xxh64_merge_round(h64, v4);
    } else {
        h64 = seed + P64_5;
    }
    h64 += n as u64;
    while pos + 8 <= n {
        let k1 = xxh64_round(0, load_le64(s, pos));
        h64 = rotl(h64 ^ k1, 27) * P64_1 + P64_4;
        pos += 8;
    }
    while pos + 4 <= n {
        let w = (s[pos] as u64) | ((s[pos + 1] as u64) << 8) | ((s[pos + 2] as u64) << 16) | ((s[pos + 3] as u64) << 24);
        h64 = rotl(h64 ^ (w * P64_1), 23) * P64_2 + P64_3;
        pos += 4;
    }
    while pos < n {
        h64 = rotl(h64 ^ ((s[pos] as u64) * P64_5), 11) * P64_1;
        pos += 1;
    }
    h64 ^= h64 >> 33;
    h64 *= P64_2;
    h64 ^= h64 >> 29;
    h64 *= P64_3;
    h64 ^= h64 >> 32;
    return h64;
}
