import std;
import realtime_ice from "..";

fn main() {
    // 01: higher priority pair wins; tie favors pair 1 deterministically
    let r1 = realtime_ice::choose_pair(true, 100, 100, true, 200, 150, true);
    assert(r1.ok && r1.chosen_pair == 2 && r1.priority > 0);
    let r2 = realtime_ice::choose_pair(true, 100, 100, true, 100, 100, true);
    assert(r2.ok && r2.chosen_pair == 1);

    // 02: diagnostics for zero priority and no succeeded pair
    let e1 = realtime_ice::choose_pair(true, 0, 100, true, 100, 100, true);
    assert(!e1.ok && e1.rc == 1 && realtime_ice::ice_diagnostic(e1.rc) == "invalid_candidate_priority");
    let e2 = realtime_ice::choose_pair(false, 100, 100, false, 200, 200, true);
    assert(!e2.ok && e2.rc == 2 && realtime_ice::ice_diagnostic(e2.rc) == "no_succeeded_ice_pair");

    // 03: single succeeded pair selected even if lower priority
    let r3 = realtime_ice::choose_pair(true, 50, 50, false, 900, 900, false);
    assert(r3.ok && r3.chosen_pair == 1);
    // diagnostic coverage
    assert(realtime_ice::ice_diagnostic(0) == "ok");
    assert(realtime_ice::ice_diagnostic(1) == "invalid_candidate_priority");
    assert(realtime_ice::ice_diagnostic(2) == "no_succeeded_ice_pair");
    assert(realtime_ice::ice_diagnostic(99) == "unknown_ice_error");
    assert(realtime_ice::ice_diagnostic(-1) == "unknown_ice_error");
    // edge coverage
    let r4 = realtime_ice::choose_pair(false, 900, 900, true, 50, 50, false);
    assert(r4.ok && r4.chosen_pair == 2);
    print("E2E OK");
}
