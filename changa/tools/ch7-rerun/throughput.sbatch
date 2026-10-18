#!/bin/bash
#SBATCH --partition=kura
#SBATCH --exclusive
#SBATCH --nodes=1
#SBATCH --time=0-06:00:00
#SBATCH --job-name=cvzthru
#SBATCH --output=/data/casch/charm-stuff/rerun-ch7/throughput-%j.out
# Chapter 7 EQ2: conversion time, peak RSS and output size of every retained
# trace with the pinned charmvz-cpp build, three repetitions each (one cold,
# two warm), then the codec comparison. Exclusive node; traces, outputs and
# all writes on node-local /tmp. Cold = trace pages evicted with
# POSIX_FADV_DONTNEED immediately before the run (fincore records it).
set -eu
ROOT=/data/casch/charm-stuff/rerun-ch7
ENV=/data/casch/tools/envs/charmvz
PY="$ENV/bin/python -I"
export LD_LIBRARY_PATH="$ENV/lib:${LD_LIBRARY_PATH:-}"
WORK=/tmp/cvzthru.$SLURM_JOB_ID
RES=$ROOT/results-$SLURM_JOB_ID
mkdir -p "$WORK/traces" "$RES"
trap 'cp "$WORK"/*.log "$RES"/ 2>/dev/null || true; rm -rf "$WORK"' EXIT

echo "node $(hostname) $(date -Is) kernel $(uname -r)"
lscpu | grep -E 'Model name|^CPU\(s\)|Thread|Core'; free -g | head -2
df -hT /tmp | tail -1; lsblk -d -o NAME,MODEL,SIZE,ROTA | cat
for v in pinned uncompressed snappy zstd9; do
  echo "$v exe $(sha256sum < $ROOT/build-$v/charmvz | cut -c1-16) lib $(sha256sum < $ROOT/build-$v/libcharmvz_lib.so | cut -c1-16) -> $(ldd $ROOT/build-$v/charmvz | grep charmvz_lib | awk '{print $3}')"
done

echo "=== stage $(date -Is)"
T=$ROOT/traces
for l in changa-smoke-598495 leanmd80-198101 leanmd-val-600520; do cp -r "$T/$l" "$WORK/traces/"; done
mkdir -p "$WORK/traces/changa-default0-605954"
cp /data/casch/charm-stuff/charm-benchmarks/changa/changa_bench/000000/000000_run-program/work/ChaNGa.{*.log.gz,sts,projrc} "$WORK/traces/changa-default0-605954/"
x() { mkdir -p "$WORK/traces/$1"; tar -xzf "$T/tar/$2" -C "$WORK/traces/$1"; }
x changa-ppn0-605957 trace_605957_1_1.tar.gz
x changa-ppn1-605958 trace_605958_2_2.tar.gz
x changa-ppn2-605959 trace_605959_4_4.tar.gz
x leanmd-sweep1-605951 trace_605951_1_20.tar.gz
x leanmd-sweep2-605952 trace_605952_2_40.tar.gz
x leanmd-sweep4-605953 trace_605953_4_80.tar.gz
grep -E "^[0-9a-f]{64}  ($(ls "$WORK/traces" | paste -sd'|'))/" "$T/ch7-trace-inputs.sha256" > "$WORK/manifest.sha256"
echo "manifest lines for staged traces: $(wc -l < "$WORK/manifest.sha256") files staged: $(find "$WORK/traces" -type f | wc -l)"
(cd "$WORK/traces" && sha256sum --quiet -c "$WORK/manifest.sha256") && echo "MANIFEST OK"
sync

step_args() { case $1 in changa-default0*|changa-ppn*) echo "-s GravityPhase" ;; *) echo "" ;; esac; }

run() {  # run <variant> <label> <rep> <cold|warm>
  local v=$1 l=$2 r=$3 c=$4 tr="$WORK/traces/$2" out="$WORK/out"
  rm -rf "$out"; sync
  [ "$c" = cold ] && $PY $ROOT/tools/evict.py "$tr"/*
  resident=na
  command -v fincore > /dev/null && resident=$(fincore -b -n -o RES "$tr"/* | awk '{s+=$1} END{print s+0}')
  local tf="$WORK/timing"
  $PY /data/casch/tools/runtime.py "$ROOT/build-$v/charmvz" -l "$tr" -o "$out" $(step_args "$l") \
      > "$WORK/$v-$l-$r.log" 2> "$tf" || { echo "FAILED $v $l $r"; cat "$tf"; return 0; }
  sync
  local in_b out_b rows
  in_b=$(cat "$tr"/* | wc -c)
  out_b=$(du -sb "$out" | cut -f1)
  rows=$($PY -c "import pyarrow.parquet as pq,sys; print(pq.ParquetFile(sys.argv[1]).metadata.num_rows)" "$out/execution.parquet")
  printf 'RESULT variant=%s trace=%s rep=%s cache=%s resident_bytes=%s input_bytes=%s exec_rows=%s output_bytes=%s %s\n' \
    "$v" "$l" "$r" "$c" "$resident" "$in_b" "$rows" "$out_b" "$(tr '\n' ' ' < "$tf")"
}

LABELS="changa-smoke-598495 leanmd80-198101 changa-ppn0-605957 changa-ppn1-605958 changa-ppn2-605959 changa-default0-605954 leanmd-val-600520 leanmd-sweep1-605951 leanmd-sweep2-605952 leanmd-sweep4-605953"
echo "=== throughput $(date -Is)"
for l in $LABELS; do
  run pinned "$l" 1 cold
  run pinned "$l" 2 warm
  run pinned "$l" 3 warm
  $PY $ROOT/tools/digest_tables.py "$WORK/out" | sed "s/^/DIGEST $l /"
  du -b "$WORK"/out/*.parquet | sed "s|$WORK/out/||; s/^/TABLEBYTES $l /"
  grep -h -E 'Peak|Total logs|timesteps' "$WORK/pinned-$l-3.log" | sed "s/^/LOG $l /" || true
done

echo "=== codecs $(date -Is)"
for l in changa-smoke-598495 leanmd80-198101 changa-default0-605954; do
  for r in 1 2 3; do
    for v in uncompressed snappy pinned zstd9; do run "$v" "$l" "$r" warm; done
  done
done
echo "=== done $(date -Is)"
