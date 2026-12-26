import fcntl
import os
import shutil
import subprocess
import time
from contextlib import ExitStack
from pathlib import Path

HOME = Path.home()
ROOTS = [HOME / "Developer", HOME / ".t3/worktrees", HOME / ".t3/scratch"]
SKIP = {".git", ".venv", "node_modules", ".pnpm-store", "vendor"}


def targets(root):
    for directory, names, _ in os.walk(root):
        names[:] = [name for name in names if name not in SKIP]
        if "target" in names:
            names.remove("target")
            target = Path(directory) / "target"
            if target.resolve() != target or not (target.parent / "Cargo.toml").is_file():
                continue
            tag = target / "CACHEDIR.TAG"
            if tag.is_file() and tag.read_bytes().startswith(b"Signature: 8a477f597d28d172789f06886806bc55"):
                yield target


def building():
    return subprocess.run(["/usr/bin/pgrep", "-x", "cargo|rustc|rustdoc"], stdout=subprocess.DEVNULL).returncode != 1


def fail(error):
    raise error


def clean(target, cutoff):
    if not (target / ".rustc_info.json").is_file():
        return
    for directory, names, files in os.walk(target, onerror=fail):
        for name in [".", *names, *files]:
            if (Path(directory) / name).lstat().st_mtime >= cutoff:
                return
    if any((parent / ".git").exists() for parent in target.parents):
        if subprocess.check_output(["/usr/bin/git", "ls-files", "--", "target"], cwd=target.parent):
            return
    opened = subprocess.check_output(["/usr/sbin/lsof", "-nP", "-Fn"])
    if b"\nn" + os.fsencode(target) in opened or building():
        return
    for profile in (target / "debug", target / "release"):
        lock = profile / ".cargo-lock"
        if profile.is_symlink() or lock.is_symlink() or not lock.is_file():
            continue
        if not all((profile / name).is_dir() for name in (".fingerprint", "deps")):
            continue
        with ExitStack() as locks:
            for path in profile.glob(".cargo*lock"):
                handle = locks.enter_context(path.open("rb"))
                fcntl.flock(handle, fcntl.LOCK_EX | fcntl.LOCK_NB)
            if profile.stat().st_mtime < cutoff and not building():
                shutil.rmtree(profile)


if __name__ == "__main__":
    cutoff = time.time() - 48 * 3600
    if not building():
        for root in ROOTS:
            if root.is_symlink():
                continue
            for target in targets(root):
                try:
                    clean(target, cutoff)
                except (OSError, subprocess.CalledProcessError):
                    continue
