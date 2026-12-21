import std;
import fs_metadata from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
import os;
fn main() {
    let home = str("stat-", random_seed()); let file = str(home, "/a"); let link = str(home, "/b"); let dir = str(home, "/c");
    assert(make_dir(home) && symlink("a", link) && make_dir(dir));
    let names = ["a", "b", "c", "d", "", "..", "a/b", "a\x00b"]; var k = 0;
    for n in 8 {
        assert(write_file(file, "1234567"[0..n]) && chmod(file, 384));
        for i in names.len { for flag in 2 {
            var x = fs_metadata::Metadata { size: 77, .. }; let rc = fs_metadata::stat_path(home, names[i], flag == 1, x);
            let want = i < 3; var ok = x.size == 77 && x.kind == 0 && rc == (if i == 3 { 2 } else { 1 });
            if i == 0 || (i == 1 && flag == 1) { ok = x.size == n && x.kind == 1 && x.mode == 384 && x.link == (i == 1); }
            else if i == 1 { ok = x.kind == 3 && x.size == 1 && x.link; }
            else if i == 2 { ok = x.kind == 2 && !x.link; }
            law(k, want, rc == 0, ok); k += 1;
        } }
    }
    var m1 = fs_metadata::Metadata { .. };
    var m2 = fs_metadata::Metadata { .. };
    let r1 = fs_metadata::stat_path(home, "a", false, m1);
    let r2 = fs_metadata::stat_path(home, "c", false, m2);
    law(k, true, r1 == 0 && r2 == 0, fs_metadata::is_file(m1) && fs_metadata::is_dir(m2) && !fs_metadata::is_readonly(m1) && !fs_metadata::is_executable(m1) && fs_metadata::same_file_meta(m1, m1) && !fs_metadata::same_file_meta(m1, m2));
    assert(delete_file(file) && delete_file(link) && delete_dir(dir) && delete_dir(home));
}
