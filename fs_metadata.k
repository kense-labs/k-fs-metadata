namespace fs_metadata;
import std;
import os;

struct Metadata { kind: i32 = 0, mode: i32 = 0, size: i64 = 0, mtime_seconds: i64 = 0, link: bool = false }

inline fn metadata_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid path"; }
    if rc == 2 { return "inaccessible"; }
    if rc == 3 { return "outside root"; }
    return "unstable metadata";
}

inline fn is_file(m: const Metadata&) -> bool { return m.kind == 1; }
inline fn is_dir(m: const Metadata&) -> bool { return m.kind == 2; }
inline fn is_symlink(m: const Metadata&) -> bool { return m.kind == 3 || m.link; }
inline fn is_readonly(m: const Metadata&) -> bool { return (m.mode & 146) == 0; }
inline fn is_executable(m: const Metadata&) -> bool { return (m.mode & 73) != 0; }
inline fn same_file_meta(a: const Metadata&, b: const Metadata&) -> bool {
    return a.kind == b.kind && a.mode == b.mode && a.size == b.size && a.mtime_seconds == b.mtime_seconds;
}

// One component below a trusted directory, no traversal. A followed link must resolve inside root.
inline fn stat_path(root: const u8[:], name: const u8[:], follow: bool, out: Metadata&) -> i64 {
    if name.len == 0 || name == "." || name == ".." || contains(name, 47) || contains(name, 0) { return 1; }
    if contains(root, 0) || stat_kind(root, false) != 2 { return 1; }
    var path: u8[>..] = [];
    if !realpath(root, path) { return 2; }
    if path.len > 1 { path.push(47); }
    let base_len = path.len;
    path.append(name);
    let raw = stat_kind(path, false);
    if raw == 0 { return 2; }
    var target: u8[>..] = [];
    if raw == 3 && follow {
        if !realpath(path, target) { return 2; }
        if base_len > 1 && (target.len < base_len || target[0..base_len] != path[0..base_len]) {
            if target[..] != path[0..base_len - 1] { return 3; }
        }
    } else {
        target.append(path);
    }
    let kind = stat_kind(target, false);
    let mode = stat_mode(target, false);
    let size = stat_size(target, false);
    let stamp = stat_mtime(target, false);
    if kind == 0 || mode < 0 || size < 0 || kind != stat_kind(target, false) || raw != stat_kind(path, false) { return 4; }
    out.kind = kind;
    out.mode = mode;
    out.size = size;
    out.mtime_seconds = stamp;
    out.link = raw == 3;
    return 0;
}
