namespace realtime_ice_core;
import std;

// RFC 8445 section 5.7.2 pair priority: 2^32*min(G,D) + 2*max(G,D) + (G>D ? 1 : 0)
inline fn pair_priority(local_p: u64, remote_p: u64, controlling: bool) -> u64 {
    let g = if controlling { local_p } else { remote_p };
    let d = if controlling { remote_p } else { local_p };
    let mn = if g < d { g } else { d };
    let mx = if g > d { g } else { d };
    let tie: u64 = if g > d { 1 } else { 0 };
    return (mn << 32) + 2 * mx + tie;
}
