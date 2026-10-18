#!/bin/bash
#SBATCH --partition=kura
#SBATCH --nodes=1
#SBATCH --cpus-per-task=1
#SBATCH --time=0-00:20:00
#SBATCH --job-name=eq3collect
#SBATCH --output=/data/casch/charm-stuff/rerun-ch7/eq3/collect-%j.out
# After every EQ3 workpackage: mark both JUBE runs finished and scrape their
# timings with charm-benchmarks changa/tools/collect_timings.py.
set -u
R=/data/casch/charm-stuff/rerun-ch7/eq3
cd "$R"
for id in 0 1; do jube continue changa/changa_bench --id $id > /dev/null 2>&1 || true; done
jube info changa/changa_bench --id 0 | tail -6
jube info changa/changa_bench --id 1 | tail -6
python3 /data/casch/charm-stuff/charm-benchmarks/changa/tools/collect_timings.py "$R/results" \
  "$R/changa/changa_bench/000000" "$R/changa/changa_bench/000001"
ls -l "$R/results"
grep -l -i -E "flush|error" changa/changa_bench/00000[01]/*/work/job.err 2>/dev/null | head
