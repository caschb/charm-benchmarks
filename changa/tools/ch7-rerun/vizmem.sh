#!/bin/bash
# Chapter 7 analysis-layer memory: charmvz-viz entry points on the largest
# ChaNGa conversion (20-process layout, 88.5 M executions) under the same
# cgroup limits as the constrained conversions. Uses the package's own
# tools/constrained_viz.sh (memprobe.py inside a MemoryMax scope, swap off).
set -u
V=/home/casch/Projects/thesis_stuff/charmvz-cpp/charmvz-viz
O=/data/rerun-ch7/out/changa-default0-605954
# R can be overridden to keep an earlier run's results.
R=${R:-/data/rerun-ch7/vizmem/results.txt}
mkdir -p /data/rerun-ch7/vizmem/tmp
# Spill directory of both engines.
export POLARS_TEMP_DIR=/data/rerun-ch7/vizmem/tmp
echo "# $(date -Is) $(uname -r) charmvz-cpp $(git -C $V rev-parse --short HEAD) $(cd $V && uv run -q python -c 'import duckdb, polars; print("polars", polars.__version__, "duckdb", duckdb.__version__)')" >> $R
F="usage_profile per_pe_utilization load_imbalance_score time_profile percent_imbalance noise_miner"
for rep in 1 2 3; do
  for lim in 28G 2G 1G; do
    $V/tools/constrained_viz.sh $lim $O $F | sed "s/^/RESULT rep=$rep /" | tee -a $R
  done
done
echo "# done $(date -Is)" >> $R
