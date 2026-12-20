import std;
import realtime_ice from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let b_vals: u64[3] = [50, 100, 200];
    for aok in 2 {
        for bok in 2 {
            for bi in 3 {
                for ctrl in 2 {
                    let r = realtime_ice::choose_pair(aok == 1, 100, 100, bok == 1, b_vals[bi], b_vals[bi], ctrl == 1);
                    let exp = aok == 1 || bok == 1;
                    let want = if !exp { 0 } else if aok == 1 && bok == 0 { 1 } else if aok == 0 && bok == 1 { 2 } else if b_vals[bi] > 100 { 2 } else { 1 };
                    let post = if exp {
                        r.rc == 0 && r.chosen_pair == want && r.priority > 0
                    } else {
                        r.rc == 2 && r.chosen_pair == 0
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
