#!/bin/bash
# Chapter 7 EQ2 constrained-memory conversions on the workstation.
# Each run is a transient systemd user scope with MemoryMax=<limit> and
# MemorySwapMax=0, so exceeding the limit is an OOM kill, not paging. Inside
# the scope the converter runs under a getrusage wrapper; the scope's own
# memory.max, memory.peak and oom_kill counters are read before it ends, which
# confirms the limit from inside. Spill and output on NVMe ext4 (/data).
# Output of every budgeted run is compared exactly with the same trace's
# unlimited reference (charmvz-cpp tools/compare_tables.py --exact).
set -u
# B and W can be overridden to measure another build or keep an earlier run.
B=${B:-/data/rerun-ch7/build/charmvz-rel/charmvz}
CMP=/home/casch/Projects/thesis_stuff/charmvz-cpp/tools/compare_tables.py
T=/data/rerun-ch7/traces
W=${W:-/data/rerun-ch7/constrained}
R=$W/results.txt
mkdir -p $W/spill
echo "# $(date -Is) $(uname -r) $(lscpu | sed -n 's/^Model name: *//p')" >> $R

step() { case $1 in changa-default0*|changa-ppn*) echo "-s GravityPhase" ;; *) echo "" ;; esac; }

run() {  # run <trace> <limit> <budget> <rep>
  local tr=$1 lim=$2 bud=$3 rep=$4
  local name=$tr-$lim-$bud-$rep out=$W/out-$tr-$lim-$bud
  rm -rf $out; sync
  local stats; stats=$(mktemp)
  systemd-run --user --scope --quiet -p MemoryMax=$lim -p MemorySwapMax=0 -p OOMPolicy=continue \
    -- sh -c '
      stats=$1 log=$2; shift 2
      cg=/sys/fs/cgroup$(sed -n "s/^0:://p" /proc/self/cgroup)
      echo "cg_max=$(cat $cg/memory.max) cg_swap_max=$(cat $cg/memory.swap.max)" > $stats
      python3 -I -c "
import resource, subprocess, sys, time
t0 = time.monotonic()
rc = subprocess.call(sys.argv[2:], stdout=open(sys.argv[1], \"w\"), stderr=subprocess.STDOUT)
w = time.monotonic() - t0
u = resource.getrusage(resource.RUSAGE_CHILDREN)
print(f\"rc={rc} wall_s={w:.2f} peak_rss_mib={u.ru_maxrss/1024:.1f} user_s={u.ru_utime:.2f} sys_s={u.ru_stime:.2f}\")
sys.exit(rc)
" "$log" "$@" >> $stats
      echo "cg_peak_mib=$(( $(cat $cg/memory.peak) / 1048576 )) oom_kills=$(sed -n "s/^oom_kill //p" $cg/memory.events)" >> $stats
    ' sh $stats $W/$name.log $B -l $T/$tr/ -o $out $(step $tr) --memory-budget $bud --spill-dir $W/spill
  local spilled; spilled=$(sed -n 's/.* \([0-9.]* [KMGT]*i*B\) written in total.*/\1/p' $W/$name.log | tr ' ' '_')
  local ident=ref
  if [ "$bud" != 0 ] || [ "$lim" != 28G ]; then
    if grep -q 'rc=0' $stats; then
      uv run -q --with pyarrow python -I $CMP --exact $W/out-$tr-28G-0 $out > $W/$name.compare 2>&1 && ident=yes || ident=no
    else ident=na; fi
  fi
  echo "RESULT trace=$tr limit=$lim budget=$bud rep=$rep $(tr '\n' ' ' < $stats)spilled=${spilled:-0} spill_left=$(ls $W/spill | wc -l) identical=$ident" | tee -a $R
  rm -f $stats
}

for rep in 1 2 3; do
  for tr in changa-default0-605954 changa-ppn2-605959; do
    run $tr 28G 0 $rep
    run $tr 2G 0 $rep
    run $tr 2G 1G $rep
    run $tr 1G 512M $rep
  done
  for tr in changa-smoke-598495 leanmd80-198101 leanmd-val-600520; do
    run $tr 28G 0 $rep
    run $tr 1G 512M $rep
    run $tr 512M 256M $rep
  done
done
echo "# done $(date -Is)" >> $R
