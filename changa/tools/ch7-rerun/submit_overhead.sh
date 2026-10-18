#!/bin/bash
# EQ3 rerun: the base/tracing overhead pair of charm-benchmarks changa/bench.yml
# (tags cosmo ppn overhead) at the ChaNGa commit that produced the 2026-08-26
# traced sweep. Runs on a Kabre login node; it only prepares directories and
# submits.
#
# Layout: a private copy of the benchmark tree, so the shared checkout's
# changa/src stays where it is. bench.yml is taken verbatim from charm-benchmarks
# cc3d457 (the version the 2026-08-26 sweep ran with); deps/ is the shared tree.
#
# The tracing workpackages write up to 3.4 GB of trace each before their
# postprocess deletes it, and the Lustre quota has about 12 GB free, so the nine
# tracing jobs are submitted held and chained with afterany; the base jobs, which
# write no trace, run freely.
set -eu
R=/data/casch/charm-stuff/rerun-ch7/eq3
SHARED=/data/casch/charm-stuff/charm-benchmarks
CHANGA=ce6d687750cf6b12753c0fae52fe93852dfb145f
PLATFORM=/data/casch/JUBE/platform/slurm

mkdir -p "$R/changa"
cp "$R/bench.yml" "$R/changa/bench.yml"
echo "c272f09613656b0762e17abce1280e88077e4de8be84131aedb45caef6063d1c  $R/changa/bench.yml" | sha256sum -c
ln -sfn "$SHARED/deps" "$R/deps"
if [ ! -d "$R/changa/src/.git" ]; then
  git clone -q --local "$SHARED/changa/src" "$R/changa/src"
fi
git -C "$R/changa/src" checkout -q -B ch7-overhead "$CHANGA"
test "$(git -C "$R/changa/src" rev-parse HEAD)" = "$CHANGA"
test -z "$(git -C "$R/changa/src" status --porcelain)"
echo "ChaNGa $(git -C "$R/changa/src" log -1 --format='%h %s')"

cd "$R"
jube run changa/bench.yml --include-path "$PLATFORM" --tag base cosmo ppn overhead
SBATCH_HOLD=1 jube run changa/bench.yml --include-path "$PLATFORM" --tag tracing cosmo ppn overhead

# Chain the held tracing jobs smallest cell first, then release them.
held=$(squeue -u "$USER" -h -t PD -r -o "%i %D %r" | awk '$3 ~ /JobHeldUser/ {print $2, $1}' | sort -n -k1,1 -k2,2 | awk '{print $2}')
prev=
for j in $held; do
  [ -n "$prev" ] && scontrol update JobId="$j" Dependency="afterany:$prev"
  scontrol release "$j"
  prev=$j
done
echo "tracing chain: $held"
squeue -u "$USER" -o "%.10i %.10P %.12j %.3t %.6D %R"
