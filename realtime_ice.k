namespace realtime_ice;
import std;
import .internal.realtime_ice_core;

struct IceChoice {
    ok:          bool = false,
    rc:          i64  = 0,
    chosen_pair: i64  = 0, // 1=pairA, 2=pairB
    priority:    u64  = 0,
}

inline fn ice_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_candidate_priority"; }
    if rc == 2 { return "no_succeeded_ice_pair"; }
    return "unknown_ice_error";
}

inline fn choose_pair(
    a_ok:        bool,
    a_local:     u64,
    a_remote:    u64,
    b_ok:        bool,
    b_local:     u64,
    b_remote:    u64,
    controlling: bool,
) -> IceChoice {
    if a_local == 0 || a_remote == 0 || b_local == 0 || b_remote == 0 {
        return IceChoice { ok: false, rc: 1, .. };
    }
    if !a_ok && !b_ok {
        return IceChoice { ok: false, rc: 2, .. };
    }
    let p_a = realtime_ice_core::pair_priority(a_local, a_remote, controlling);
    let p_b = realtime_ice_core::pair_priority(b_local, b_remote, controlling);
    if a_ok && !b_ok {
        return IceChoice { ok: true, rc: 0, chosen_pair: 1, priority: p_a };
    }
    if !a_ok && b_ok {
        return IceChoice { ok: true, rc: 0, chosen_pair: 2, priority: p_b };
    }
    if p_b > p_a {
        return IceChoice { ok: true, rc: 0, chosen_pair: 2, priority: p_b };
    }
    return IceChoice { ok: true, rc: 0, chosen_pair: 1, priority: p_a };
}
