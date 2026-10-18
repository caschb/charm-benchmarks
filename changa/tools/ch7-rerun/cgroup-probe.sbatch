#!/bin/bash
#SBATCH --partition=kura
#SBATCH --nodes=1
#SBATCH --exclusive
#SBATCH --mem=2G
#SBATCH --time=0-00:05:00
#SBATCH --job-name=cgprobe
#SBATCH --output=/data/casch/charm-stuff/cgprobe-%j.out
# Does Slurm enforce --mem on kura? Allocate and touch 3 GiB under --mem=2G.
set -u
hostname; uname -r; date -Is
echo "cgroup fs: $(stat -fc %T /sys/fs/cgroup)"
cat /proc/self/cgroup
for f in /sys/fs/cgroup/memory/slurm/uid_$(id -u)/job_${SLURM_JOB_ID}/memory.limit_in_bytes \
         /sys/fs/cgroup/memory/slurm/uid_$(id -u)/job_${SLURM_JOB_ID}/memory.memsw.limit_in_bytes; do
  echo "$f: $(cat $f 2>&1)"; done
scontrol show config | grep -E 'TaskPlugin|ProctrackType|SelectTypeParameters|JobAcctGatherParams|MemLimitEnforce'
cat /etc/slurm/cgroup.conf 2>/dev/null
/data/casch/tools/envs/charmvz/bin/python - <<'PY'
import resource
b = bytearray(3 * 1024**3)
for i in range(0, len(b), 4096): b[i] = 1
print("touched 3 GiB; maxrss KB", resource.getrusage(resource.RUSAGE_SELF).ru_maxrss)
PY
echo "exit $?"
