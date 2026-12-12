#!/usr/bin/env python3
"""Run a command and report wall time and peak RSS.

GNU time is not installed on Kabre's compute nodes and the bash builtin does
not report memory, so this stands in. ru_maxrss from RUSAGE_CHILDREN is the
high-water mark of the child, in kilobytes on Linux.
"""
import resource
import subprocess
import sys
import time

start = time.monotonic()
completed = subprocess.run(sys.argv[1:])
wall = time.monotonic() - start
usage = resource.getrusage(resource.RUSAGE_CHILDREN)

print(f"WALL_S {wall:.2f}", file=sys.stderr)
print(f"MAXRSS_KB {usage.ru_maxrss}", file=sys.stderr)
print(f"USER_S {usage.ru_utime:.2f}", file=sys.stderr)
print(f"SYS_S {usage.ru_stime:.2f}", file=sys.stderr)
sys.exit(completed.returncode)
