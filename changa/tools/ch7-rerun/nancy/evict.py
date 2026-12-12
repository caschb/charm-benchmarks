#!/usr/bin/env python3
"""Drop the page-cache pages of the given files (POSIX_FADV_DONTNEED).

Unprivileged replacement for drop_caches: clean pages of a file the caller
can open are released, so the next read of the trace comes from disk.
"""
import os
import sys

for p in sys.argv[1:]:
    fd = os.open(p, os.O_RDONLY)
    try:
        os.fdatasync(fd)
        os.posix_fadvise(fd, 0, 0, os.POSIX_FADV_DONTNEED)
    finally:
        os.close(fd)
