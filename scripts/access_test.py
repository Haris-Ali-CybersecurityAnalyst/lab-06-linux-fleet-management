#!/usr/bin/env python3
"""Test real file access for every user, as that user.

Reading mode bits is not enough: groups, setgid, ACLs and masks interact. Each
test starts a child process, drops to the target user and performs the operation.

Usage: sudo python3 access_test.py [--dir /srv/project]
"""

import argparse
import grp
import os
import pwd
import subprocess
import sys
from pathlib import Path

# user, may list, may read, may write, may create
EXPECTED = {
    "alice": (True, True, True, True),
    "bob": (True, True, True, True),
    "carol": (True, True, False, False),
    "dave": (False, False, False, False),
}
ACTIONS = ("list", "read", "write", "create")
CHILD = """
import os, sys
action, base, name = sys.argv[1:]
os.umask(0o027)
try:
    if action == "list": os.listdir(base)
    elif action == "read": open(f"{base}/{name}").read()
    elif action == "write": open(f"{base}/{name}", "a").write("x")
    else: open(f"{base}/{name}.{os.getuid()}", "x").close()
except PermissionError:
    sys.exit(13)
"""


def attempt(user: str, action: str, base: Path, name: str) -> bool:
    entry = pwd.getpwnam(user)
    child = subprocess.run(
        [sys.executable, "-I", "-c", CHILD, action, str(base), name], cwd="/",
        user=entry.pw_uid, group=entry.pw_gid,
        extra_groups=os.getgrouplist(user, entry.pw_gid), capture_output=True, text=True)
    if child.returncode not in (0, 13):
        raise RuntimeError(f"{user} {action}: {child.stderr.strip()}")
    return child.returncode == 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dir", type=Path, default=Path("/srv/project"))
    parser.add_argument("--group", default="engineers")
    args = parser.parse_args()
    if os.geteuid() != 0:
        parser.error("run as root, so that the test can switch users")

    # alice creates the probe file, so inheritance is part of the test.
    name = f".access-test-{os.getpid()}"
    probe = args.dir / name
    try:
        owner = pwd.getpwnam("alice")
        subprocess.run(
            [sys.executable, "-I", "-c",
             "import os,sys; os.umask(0o027); open(sys.argv[1], 'x').write('probe')",
             str(probe)],
            check=True, user=owner.pw_uid, group=owner.pw_gid,
            extra_groups=os.getgrouplist("alice", owner.pw_gid), cwd="/")
        if grp.getgrgid(probe.stat().st_gid).gr_name != args.group:
            print("FAIL  setgid: new file did not inherit the project group")
            return 1

        failed = total = 0
        for user, expected in EXPECTED.items():
            for action, want in zip(ACTIONS, expected, strict=True):
                got = attempt(user, action, args.dir, name)
                total, failed = total + 1, failed + (got != want)
                print(f"{'PASS' if got == want else 'FAIL'}  {user:<6} {action:<7}"
                      f"{'allowed' if got else 'denied'}")
        print(f"\n{total - failed}/{total} access tests passed")
        return 1 if failed else 0
    finally:
        for leftover in args.dir.glob(f"{name}*"):
            leftover.unlink()


if __name__ == "__main__":
    raise SystemExit(main())
