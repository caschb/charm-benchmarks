#!/bin/bash
# Persistence, replay and placement trade-off on the regenerated ppn cells.
set -u
builtin cd /data/rerun-ch7/phase2
UV="uv run -q --with polars --with numpy --with scikit-learn python"
L=/data/rerun-ch7/logs
for c in ppn0 ppn1 ppn2; do
  echo "$(date -Is) $c"
  $UV gate_eval.py data/$c > $L/gate_eval-$c.log 2>&1
  $UV seeds_check.py data/$c 5 > $L/seeds_check-$c.log 2>&1
  $UV tradeoff_gated.py data/$c 19 5 > $L/tradeoff_gated-$c.log 2>&1
  $UV lb_replay.py data/$c > $L/lb_replay-$c.log 2>&1
done
echo ALL_DONE
