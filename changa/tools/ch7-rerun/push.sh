#!/bin/bash
set -eu
R=kabre:/data/casch/charm-stuff/rerun-ch7/traces
ssh kabre 'mkdir -p /data/casch/charm-stuff/rerun-ch7/traces/tar'
rsync -a --chmod=F644 -L /data/rerun-ch7/traces/changa-smoke-598495 /data/rerun-ch7/traces/leanmd80-198101 /data/rerun-ch7/traces/leanmd-val-600520 $R/
rsync -a --chmod=F644 /data/ccgrid/changa_bench/000001/*/work/trace_*.tar.gz /data/ccgrid/leanmd_bench/000000/*/work/trace_*.tar.gz $R/tar/
rsync -a /home/casch/Projects/thesis_stuff/master-thesis/thesis/data/ch7-trace-inputs.sha256 /home/casch/Projects/thesis_stuff/master-thesis/thesis/data/ch7-trace-archives.sha256 $R/
echo PUSH_DONE
