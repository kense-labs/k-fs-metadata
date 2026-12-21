import std;
import fs_metadata from "..";
import os;
fn main() {
    let home = str("meta-", random_seed()); let path = str(home, "/file"); let link = str(home, "/link"); let ext = str(home, "/ext"); assert(make_dir(home) && write_file(path, "") && chmod(path, 384) && utimes(path, 951782400) && symlink("file", link) && symlink("..", ext));
    var x = fs_metadata::Metadata { .. }; assert(fs_metadata::stat_path(home, "link", true, x) == 0 && x.kind == 1 && x.size == 0 && x.mode == 384 && x.link && x.mtime_seconds == 951782400);
    assert(fs_metadata::is_file(x) && !fs_metadata::is_dir(x) && fs_metadata::is_symlink(x) && !fs_metadata::is_readonly(x) && !fs_metadata::is_executable(x));
    assert(fs_metadata::metadata_diagnostic(fs_metadata::stat_path(home, "ext", true, x)) == "outside root" && x.mode == 384);
    if getuid() != 0 { assert(chmod(home, 0)); let rc = fs_metadata::stat_path(home, "file", false, x); assert(chmod(home, 448) && rc != 0 && x.mtime_seconds == 951782400); }
    var y = fs_metadata::Metadata { .. }; assert(fs_metadata::stat_path(home, "file", false, y) == 0 && y.mode == x.mode && !y.link && fs_metadata::same_file_meta(x, y));
    assert(delete_file(path) && fs_metadata::stat_path(home, "link", true, x) == 2 && x.kind == 1);
    assert(fs_metadata::stat_path(home, "link", false, x) == 0 && x.kind == 3 && x.size == 4);
    assert(delete_file(link) && delete_file(ext) && delete_dir(home)); print("E2E OK");
}
