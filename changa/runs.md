# ChaNGa run log

Session log of actual ChaNGa runs on Kabré: what was submitted, whether it
finished, and anything unusual. See [bench.yml](bench.yml) for the benchmark definition
itself and [README.md](../README.md) for how the pieces of this repo fit together.

Unlike [leanmd/runs.md](../leanmd/runs.md), the entries below were driven over `ssh` from a
laptop rather than from an Emacs `*Shell*` session on the cluster, so the
blocks record the command and its captured output rather than being live
babel sessions.

Entries dated before \[2026-08-07\] were written when this file was
`runs/changa.org` and the benchmark definition was `bench-changa.yml` at the
repo root. Their paths are left as they were recorded.

**The outputs these entries describe are no longer on the cluster.** The `work/`
directories of `changa_bench/000000` through `000008` were deleted on
\[2026-08-12\]; the run IDs below still resolve to their JUBE metadata, but the
traces, physics CSVs and ChaNGa outputs survive only on an off-cluster backup.
See the \[2026-08-12\] entry.

## \[2026-07-24 Fri\]

/Moved verbatim from `runs/leanmd.org` on \[2026-08-07\] when the repo was
reorganized into per-program directories: this session is ChaNGa work that
had been recorded in the LeanMD log. Nothing in the transcript was changed,
so its paths refer to the pre-reorganization layout – `bench-changa.yml` at
the repo root, `jube` invoked from `runs/`./

``` bash
squeue -u casch
```

    JOBID PARTITION     NAME     USER ST       TIME  NODES NODELIST(REASON)
                596092 kura-wide changa_r    casch  R       4:04      4 kura-1c.cnca,kura-1d.cnca,kura-2a.cnca,kura-2b.cnca

``` bash
jube run ../bench-changa.yml \
     --include-path /data/casch/JUBE/platform/slurm \
     --tag base
```

    ######################################################################
    # benchmark: changa
    # id: 5
    #
    #
    ######################################################################

    Running workpackages (#=done, 0=wait, E=error):
    000000000000000000000000000000000000000000000000000000000000 (  0/  9)

      |    stepname | all | open | wait | error | done |
      |-------------|-----|------|------|-------|------|
      | run-program |   9 |    0 |    9 |     0 |    0 |

    >>>> Benchmark information and further useful commands:
    >>>>       id: 5
    >>>>   handle: ../changa_bench
    >>>>      dir: ../changa_bench/000005
    >>>> continue: jube continue ../changa_bench --id 5
    >>>>  analyse: jube analyse ../changa_bench --id 5
    >>>>   result: jube result ../changa_bench --id 5
    >>>>     info: jube info ../changa_bench --id 5
    >>>>      log: jube log ../changa_bench --id 5
    ######################################################################

Finally got it working.

``` bash
jube continue ../changa_bench --id 5
```

    ######################################################################
    # benchmark: changa
    # id: 5
    #
    #
    ######################################################################

    Running workpackages (#=done, 0=wait, E=error):
    ############################################################ (  9/  9)

      |    stepname | all | open | wait | error | done |
      |-------------|-----|------|------|-------|------|
      | run-program |   9 |    0 |    0 |     0 |    9 |

    >>>> Benchmark information and further useful commands:
    >>>>       id: 5
    >>>>   handle: ../changa_bench
    >>>>      dir: ../changa_bench/000005
    >>>>  analyse: jube analyse ../changa_bench --id 5
    >>>>   result: jube result ../changa_bench --id 5
    >>>>     info: jube info ../changa_bench --id 5
    >>>>      log: jube log ../changa_bench --id 5
    ######################################################################

Now let's try with the tracing version

``` bash
jube run ../bench-changa.yml \
     --include-path /data/casch/JUBE/platform/slurm \
     --tag tracing
```

    ######################################################################
    # benchmark: changa
    # id: 0
    #
    #
    ######################################################################

    Running workpackages (#=done, 0=wait, E=error):
    000000000000000000000000000000000000000000000000000000000000 (  0/  9)

      |    stepname | all | open | wait | error | done |
      |-------------|-----|------|------|-------|------|
      | run-program |   9 |    0 |    9 |     0 |    0 |

    >>>> Benchmark information and further useful commands:
    >>>>       id: 0
    >>>>   handle: ../changa_bench
    >>>>      dir: ../changa_bench/000000
    >>>> continue: jube continue ../changa_bench --id 0
    >>>>  analyse: jube analyse ../changa_bench --id 0
    >>>>   result: jube result ../changa_bench --id 0
    >>>>     info: jube info ../changa_bench --id 0
    >>>>      log: jube log ../changa_bench --id 0
    ######################################################################

``` bash
squeue -u casch
```

    JOBID PARTITION     NAME     USER ST       TIME  NODES NODELIST(REASON)
                596192 kura-wide changa_r    casch  R       2:44      4 kura-1c.cnca,kura-2a.cnca,kura-2b.cnca,kura-2c.cnca

``` bash
jube continue ../changa_bench --id 0
```

    ######################################################################
    # benchmark: changa
    # id: 0
    #
    #
    ######################################################################

    Running workpackages (#=done, 0=wait, E=error):
    ########################################00000000000000000000 (  6/  9)

      |    stepname | all | open | wait | error | done |
      |-------------|-----|------|------|-------|------|
      | run-program |   9 |    0 |    3 |     0 |    6 |

    >>>> Benchmark information and further useful commands:
    >>>>       id: 0
    >>>>   handle: ../changa_bench
    >>>>      dir: ../changa_bench/000000
    >>>> continue: jube continue ../changa_bench --id 0
    >>>>  analyse: jube analyse ../changa_bench --id 0
    >>>>   result: jube result ../changa_bench --id 0
    >>>>     info: jube info ../changa_bench --id 0
    >>>>      log: jube log ../changa_bench --id 0
    ######################################################################

## \[2026-08-06 Thu\] First ChaNGa run on Kabré

Goal for the session was narrow: prove ChaNGa builds and produces a
Projections trace on Kabré at all, and that `charmvz-cpp` can read it. This
was Phase 0.2 of the initial CCGrid 2027 plan, preserved in Git history.
No JUBE sweep was run yet, deliberately, see "Why not JUBE first" below.

### Starting state

Everything needed was already in place from the LeanMD work:

- Repo at `/data/casch/charm-stuff/charm-benchmarks`, on `main` at `f2c6785`.
- All four Charm++ variants already built under `deps/prefix`:
  `charm-base`, `charm-projections`, `charm-changa`, `charm-changa-projections`.
- All submodules checked out (`changa` at `v3.5`, `deps/charm` at `v8.0.0`).
- `bench-changa.yml` already tangled, and verified byte-identical to a fresh
  tangle of `bench-changa.org` (the `.org` has a newer mtime, but that is a
  checkout artifact, not a stale `.yml`).
- No `changa_bench/` directory: no ChaNGa run had ever happened.

Note there is no `emacs` on Kabré, so the `.yml` cannot be re-tangled there.
Tangle locally and `rsync` the `.yml` up if it ever does drift.

> \[2026-08-07\] No longer applies. `bench-changa.yml` is now a tracked file
> edited directly, not tangled output, so a `git pull` on Kabré is enough and
> there is nothing to rsync. The two bullets above about tangling describe the
> state of the repo on the day of this run and are left as written.

### Why not JUBE first

`bench-changa.yml` sweeps `nodes: 1,2,4` against `problem_size: 10000,100000,1000000`,
which is nine workpackages, each `--exclusive` with a 40 minute limit, and
each rebuilding ChaNGa from scratch inside its own allocation (the build is
in the `preprocess`, which the platform jobfile embeds in the submit script).
Since ChaNGa had never been built on this machine, a build failure would have
burned nine allocations to learn one fact. So the build and the traced run
were done by hand first, in a scratch directory, at the smallest size.

### \[1\] ChaNGa builds cleanly

Reproduced the `tracing` preprocess by hand into
`/data/casch/charm-stuff/changa-smoke` via `salloc ... srun`. Took about a
minute. Configure summary worth recording:

    Charm path        .../deps/prefix/charm-changa-projections
    C++ compiler      mpicxx
    Gravity Flags     -DHEXADECAPOLE -DCHANGESOFT -DDTADJUST -DMERGE_REMOTE_REQUESTS
    SPH flags         -DM4KERNEL=1 -DWENDLAND=0 -DM6KERNEL=0 -DCOOLING_NONE
                      -DDIFFUSION -DVSIGVISC -DGDFORCE -DJEANSSOFTONLY
    Misc Flags        projections=yes sanitizer=no
    Load balancer     MultistepLB_notopo

Two things to note:

- The binary is `ChaNGa.smp.prj`, an **SMP** build. That follows from the
  Charm++ variant being built with `-DTRACING_COMMTHREAD=ON`. It matters for
  launching (see below) and for the trace: `PROCESSORS` in the `.sts` counts
  `CkNumPes() + CkNumNodes()` in SMP mode.
- `-DDTADJUST` is on and the configured load balancer is `MultistepLB_notopo`,
  so multistepping (rungs) is active. That is the persistence baseline the
  CCGrid paper needs to beat.

The `libtirpc` workaround in the preprocess does fire on Kabré:
`/usr/include/tirpc/rpc/types.h` exists, so `testdata` is built with
`-I/usr/include/tirpc -ltirpc`. Without it the generator would not compile.

### \[2\] Do not nest mpirun under srun

First attempt at the traced run used `salloc ... srun script.sh` where the
script called `mpirun -np 4`. The job sat at 0% CPU for ten minutes with
**no ChaNGa ranks started at all** - only the wrapper and `mpirun` itself
appeared in `ps`. MPICH sees `SLURM_NTASKS=1` from the surrounding `srun` and
never launches.

This is not a ChaNGa problem and not a cluster problem. `bench-changa.yml`
already does the right thing: the platform jobfile calls `$starter` (`mpirun`)
directly from the batch script. Reproduce that shape when running by hand -
use `sbatch` with `mpirun` in the body, not `srun` wrapping `mpirun`.

### \[3\] The traced run

``` bash
sbatch /data/casch/changa_trace.sbatch   # 1 node, 4 tasks, --exclusive
# body: mpirun -np 4 ./ChaNGa testdata/testdata.param +logsize 32000000
```

Job `598495`, finished in well under the 25 minute limit, exit 0.

    ChaNGa version 3.5, commit v3.5-0-g98c212cc
    Running on 4 processors/ 4 nodes with 32 TreePieces
    ...
    Big step 20 took 0.348044 seconds.
    [Partition 0][Node 0] End of program

Artifacts, exactly the set the postprocess globs for:

    ChaNGa.sts        42 KB
    ChaNGa.projrc     53 B
    ChaNGa.0.log.gz   52 MB
    ChaNGa.1.log.gz   51 MB
    ChaNGa.2.log.gz   50 MB
    ChaNGa.3.log.gz   49 MB

`.sts` highlights: `VERSION 11.0`, `TOTAL_PHASES 776`, `PROCESSORS 4`,
`SMPMODE 1 4`, `TOTAL_PAPI_EVENTS 2` (`PAPI_L2_TCM`, `PAPI_L2_TCA`), and nine
registered user events including `Node interaction`, `Particle interaction`
and `Weight Balancer`. Array chares: `TreePiece` and `LvArray` are both
`ndims=1`.

### \[4\] Trace volume is the thing to worry about

**200 MB of gzipped log for 20 steps, N=10000, on 4 PEs.** That is a trivial
configuration by any measure, and it is already at the scale where the old
CARLA-era 80-PE LeanMD traces sat.

The JUBE sweep goes to `problem_size: 1000000` (100x the particles) on
`nodes: 4` at 20 tasks each (20x the PEs).

The quota makes this a **blocker**, not a caution:

    $ lfs quota -h -u casch /data
         Filesystem    used   quota   limit   grace
              /data  48.19G      0k    100G       -

**100 GB hard limit, 48 GB already used, so ~52 GB free.** A single large
workpackage plausibly exceeds all of it, and the sweep has nine. **The sweep
cannot be run as configured.** Something has to give before Phase 0.2's JUBE
step: cut `nsteps` for the large sizes, trace only a window of steps rather
than the whole run, shrink the sweep, copy each workpackage's tarball off
Kabré and delete it before the next starts, or ask for more quota.

Worth deciding deliberately rather than by trial: the paper needs
heterogeneity and over-decomposition, not raw particle count, so the largest
`problem_size` may not be earning its storage.

Related: ChaNGa writes its own `testdata.log` into the work directory, which
the postprocess `*.log*` glob will sweep into the trace tarball. Harmless for
`charmvz-cpp` (its log filename regex requires `.<digits>.log`, so it is
skipped) but it does bloat the archive and is confusing on unpacking.

### \[5\] End to end through charmvz-cpp

Pulled the trace to the laptop and ran the `charmvz-cpp` release build
(`refactor` branch, at `93daa69`). **22 seconds**, exit 0, all eight tables:

| table                        | rows      |
|------------------------------|-----------|
| execution                    | 6,658,980 |
| message                      | 4,232,000 |
| `idle_interval`      | 81,264    |
| `migration_episode`  | 1,523     |
| `entry_method`       | 533       |
| `chare_instance`     | 234       |
| `chare_collection`   | 81        |
| `processing_element` | 4         |

Cross-checks against what ChaNGa itself reported:

- **32 TreePiece instances**, matching "Running on 4 processors/ 4 nodes with
  32 TreePieces" exactly.
- All 1,523 migrations are `TreePiece`; `LvArray` never migrates. Correct -
  TreePieces are what `Orb3dLB` moves. 30 of the 32 migrated, median
  `gap_us` 224.
- PAPI deltas populated on all 6.66M execution rows, zero nulls.

This trace is a much better exercise of the parser than the LeanMD ones,
because `TreePiece` is `ndims=1`: the pre-2026-08-06 code read a fixed four
index values and would have consumed `icputime` **and** PAPI counters as chare
indices. It also has real multi-word user event names with non-contiguous
ids, which until now only existed in synthetic unit-test fixtures.

### Still open

- No JUBE run yet. Do the volume estimate in \[4\] first.
- `runs/` now has this file; nothing is committed yet.
- Scratch dir `/data/casch/charm-stuff/changa-smoke` (~1 GB with build
  artifacts) and the helper scripts `/data/casch/changa_*.sh`,
  `/data/casch/changa_trace.sbatch` are left in place for reuse. Clean up
  when done.
- `~=charmvz-cpp= drops the PAPI counter *names*~` - fixed the same day in that
  repo; the Parquet output now carries `papi_event_0 = PAPI_L2_TCM` and
  `papi_event_1 = PAPI_L2_TCA` as Arrow schema metadata.

## \[2026-08-08 Sat\] First JUBE run of `bench.yml` - cancelled, `+logsize` is wrong

The first time `changa/bench.yml` has ever gone through JUBE; every earlier
ChaNGa run on Kabré, including all of 2026-08-07 and -08, drove `mpirun` by
hand. Run as:

``` bash
jube run changa/bench.yml \
     --include-path /data/casch/.local/share/jube/platform/slurm \
     --tag tracing cosmo
```

### The definition itself is fine

Worth stating plainly, because this is what the run was for. `jube --debug run`
expanded to the expected 3 workpackages, and the generated `submit.job` was
complete and untruncated - every `sed` rewrite survived including the new
`dEta = 0.03` one, so the comma rule held. All three workpackages built ChaNGa
from the cloned submodule without incident, jobs 598728 (1 node) / 598729 (2) /
598730 (4). Two ran; the 4-node one never left `PENDING (Resources)`.

Also confirmed in passing: the projections Charm++ is SMP, and `mpirun -np 20 ./ChaNGa` without `+ppn` gives 20 ranks x (1 worker + 1 comm) = 40 threads on a
40-PU node. Exactly saturating, so the absent `+ppn` is harmless.

### What went wrong

Step times went bimodal. From the 20-PE workpackage:

    Big step 32 took 1.774660 seconds.
    Big step 33 took 2.251789 seconds.
    Big step 34 took 146.750683 seconds.
    Big step 35 took 155.789841 seconds.
    Big step 36 took 155.532061 seconds.
    Big step 37 took 1.677535 seconds.
    Big step 38 took 1.675546 seconds.
    Big step 39 took 151.245140 seconds.

Not a gradual slowdown - a stall, and the sum of ChaNGa's own logged
sub-timings inside those steps is under half a second. The cause is
`+logsize 32000000`, inherited from `leanmd/bench.yml` with no recorded reason.
Reading `deps/charm/src/ck-perf/trace-projections.C`:

- `:157` `pool.reserve(CkpvAccess(CtrLogBufSize))` - the whole buffer is
  reserved at startup. Measured RSS was ~3.3 GB per rank.
- `:494` `flushLogBuffer()` fires only when `pool.size() =` pool.capacity()=
  and then calls `writeLog()` **synchronously**: compress the whole buffer and
  write it. Each flush produced ~250 MB of `.log.gz`. Only 7 of the 20 PEs had
  flushed by step 39 and their mtimes were staggered across the stall window.
- It then inserts `BEGIN_INTERRUPT` / `END_INTERRUPT` into the trace, so
  Projections itself treats a mid-run flush as a perturbation to be recorded.
- `:20` the default is `DefaultLogBufSize 1000000`. bench.yml asks for 32x that.

Because every substep ends in a global reduction, one PE stalling to compress
1.5 GB stalls all of them. LeanMD never showed this: its traces never fill even
the default buffer.

Cancelled all three at ~18 min. The 20-PE cell was at step 39 of 128 and would
not have finished inside its `00:40:00`; trace on disk was already 3.2 GB with
most PEs still holding unflushed buffers, against 44 GB of free quota for three
cells. Partial traces deleted - the timings were meaningless anyway.

### What this does **not** fix

Lowering `+logsize` converts rare 150 s cliffs into frequent short pauses. It
does not reduce the total bytes written or the total time spent compressing
them. The run is slow because ChaNGa at 20 PEs genuinely produces tens of GB of
trace over 128 steps, and that is a scope question, not a flag.

### Still open

- Choose the traced scope. The cleanest experiment traces few enough big steps
  that the buffer never flushes at all, so the trace carries no
  `BEGIN_INTERRUPT` gaps: `killAt` stops the run early while leaving `dDelta`
  at its 128-step value, unlike shortening `nSteps`.
- `timelimit` must go up from `00:40:00` regardless; the right value depends on
  the scope above.
- The 4-node cell has still never run.

### Re-run the same day - completed, 3 done / 0 error

`killAt = 17` (16 big steps) with `+logsize` left at 32000000, `timelimit`
01:30:00. Jobs 598731 (1 node) / 598732 (2) / 598733 (4). All three finished;
`jube continue` reports `3 done 0 error` and "Benchmark finished".

**No flush warnings on any workpackage** - `grep -c "Projections log flushed to disk"` is 0 everywhere, so no buffer filled, no `BEGIN_INTERRUPT` markers, and
Charm++ never disclaimed the timing data. That is the check to repeat after any
change to `killat`, `deta`, the PE counts or `+logsize`.

Step times are steady, with none of the 150 s cliffs of the cancelled run:

| PEs | last 3 big steps (s) | trace tarball | physics.csv | chare-substeps |
|-----|----------------------|---------------|-------------|----------------|
| 20  | 3.66 / 3.69 / 3.45   | 2.6 GB        | 10.8 MB     | 45 600         |
| 40  | 2.27 / 2.15 / 2.24   | 4.0 GB        | 21.4 MB     | 91 200         |
| 80  | 2.47 / 1.70 / 1.77   | 6.9 GB        | 42.6 MB     | 182 400        |

285 substeps in all three, as expected - the substep structure is a property of
the physics and `dDelta`, not of the PE count. TreePieces scale 160/320/640, so
the sweep totals **319 200 chare-substeps**, inside the plan's 200k-400k target.
All six rungs 0-5 appear in every cell.

Worth noting for future sizing: **trace volume grows with PE count** - 2.6, 4.0
and 6.9 GB for the same 16 steps of the same physics. It is not a fixed budget
split across more logs; more PEs means more messages and more events. Quota
went from 56.3 GB to 66.6 GB of 100 GB for the three cells.

Also worth knowing: JUBE's slurm platform returns as soon as it has submitted,
and `jube info` says "Benchmark not finished" with `#done 0` until `jube continue` is run to collect the finished jobs. That is expected rather than a
failure.

### \[2026-08-08 Sat\] Layout sweeps: `dedicated` and `ppn`, and a cleanup

Two further JUBE sweeps the same day, both prompted by asking whether the
results so far were an artifact of how the node was filled rather than of the
science.

#### Node limits on Kabré

`kura-all` no longer exists – `scontrol show partition kura-all` reports "not
found" and `sinfo -a` (which includes hidden partitions) lists thirteen, none
with that name. **No partition allows more than 4 nodes**: `kura-wide` has
`MaxNodes=4` and every other caps at 1. An 8-node job is rejected outright with
`PartitionNodeLimit` rather than queued, so the default sweep's 4-node cell is
already at the machine ceiling.

#### The layouts

The Charm++ builds are SMP (`CMK_SMP 1`) and kura nodes are 1 socket x 20
physical cores x 2 threads. Three ways of filling one:

| tag         | layout              | PEs per host | comm threads per host |
|-------------|---------------------|--------------|-----------------------|
| (default)   | 20 tasks x `+ppn 1` | 20           | 20                    |
| `dedicated` | 10 tasks x `+ppn 1` | 10           | 10                    |
| `ppn`       | 1 task x `+ppn 19`  | 19           | 1                     |

The default spends half of every node on comm threads. `ppn` is how an SMP build
is normally driven.

#### What they showed

Per-element load predictability (`tp_load`, within phase, persistence baseline)
at matched PE **and** host count:

| PEs | hosts | default | `ppn` | `dedicated`     |
|-----|-------|---------|-------|-----------------|
| ~20 | 1     | 0.883   | 0.925 | 0.928 (2 hosts) |
| ~40 | 2     | 0.706   | 0.821 | 0.830 (4 hosts) |
| ~80 | 4     | 0.644   | 0.708 | n/a (needs 8)   |

`ppn` recovers 93-95% of what `dedicated` buys while using **half** the hardware,
which settles the confound: the gain is the layout, not the extra nodes.

Wall clock per big step: `ppn` is **1.55x faster on a single host** on identical
hardware (2.23 s against 3.45 s) but scales worse – 4x the hosts buys 1.19x
against the default's 1.95x, because one comm thread per host becomes the
bottleneck. Neither layout simply wins.

**Trace volume fell 25x at one host**, 2.6 GB to 104 MB. With 20 processes per
node ChaNGa keeps 20 separate tree caches, each independently fetching remote
nodes; one process shares a cache across 19 workers. Most of the old traffic was
redundant intra-node cache requests, which is also why the single-host run got
faster.

`+ppn 39` (39 workers + 1 comm on the 40 hyperthreads) would reach 156 PEs on
4 nodes. Untested, and the only route left to a larger configuration.

#### Cleanup

Deleted the trace tarballs of the first sweep (`changa_bench/000000`, 13.2 GB),
keeping its `cube300.physics.csv`, `job.out` and `submit.job`. Those traces were
measured on the wasteful layout and are fully superseded; the derived Parquet
for all three of its cells is held off-cluster. Quota 78.7 GB -\> 65.5 GB.

Note the traces are **not** bit-reproducible – timings vary – but the sweep is
fully specified by a committed `bench.yml` and a pinned `changa/src` commit and
takes about 15 minutes, so a statistically equivalent replacement is cheap.

### \[2026-08-08 Sat\] Instrumentation overhead: the `base` / `tracing` pair

The comparison the CCGrid plan's perturbation budget asks for, run as two JUBE
invocations of the same cells with the new `overhead` tag:

``` bash
jube run changa/bench.yml --include-path /data/casch/JUBE/platform/slurm \
     --tag base    cosmo ppn overhead      # id 4
jube run changa/bench.yml --include-path /data/casch/JUBE/platform/slurm \
     --tag tracing cosmo ppn overhead      # id 5
```

Nine workpackages each – `nodes` 1/2/4 crossed with three repetitions. The
`overhead` tag is what adds the repetitions and deletes each trace after
recording its size, which is why the two ids together cost about 1 GB of quota
instead of 15.

#### What came out

19 and 38 PEs, three repetitions each, cosmological `cube300` at 16 steps:

| span            | 19 PEs | 38 PEs | 76 PEs |
|-----------------|--------|--------|--------|
| simulation loop | +3.5%  | +5.3%  | +6.4%  |
| per-PE load     | +1.1%  | +0.8%  | +1.1%  |
| heaviest chare  | +1.4%  | +0.7%  | +3.0%  |
| end to end      | +11.8% | +59.1% | +78.3% |

The end-to-end figure is dominated by the exit-time write of the Projections
logs – 4.9 s at 19 PEs, 22.6 s at 38 and 29.9 s at 76, against 0.15-0.22 s
untraced – which happens after `killAt` has stopped the loop. The load rows are
from `Orb3dLB_notopo`'s own report, which both arms print.

Note the heaviest chare inflates more than the mean does, and increasingly so:
`maxPred/avgPred` goes 1.113 -\> 1.115, 1.146 -\> 1.160, 1.185 -\> 1.216. Tracing
makes measured imbalance look slightly larger than it is and the drift is
monotone in PE count, which the two smaller cells alone did not show. Full
method and calculations are in
`ccgrid2027/overhead/analyse_overhead.py`; the paper's experimental setup
and the thesis evaluation carry the interpretation and limits.

#### The 4-node cells queued for a long time, then ran

Both arms' 76-PE workpackages sat `PENDING (Resources)` for most of the
session – `kura-wide` had seven of its eleven nodes held by another user's long
array job, and a 4-node `--exclusive` job cannot start against three idle. They
started once that cleared and all eighteen workpackages finished clean, exit 0,
no `error` files and no Projections buffer flush.

#### `du` lies on this filesystem

The first overhead run's postprocess reported **33M** for a trace that was really
about 104M, which read as a threefold drop in trace volume against the `ppn`
sweep of the same cell earlier the same day. It is not a drop. A plain `du`
counts allocated blocks and Lustre does not report them the way `du` expects:
105 MB of extracted trace measures **11K**. The postprocess now passes
`--apparent-size`.

What gave it away was that the two runs were byte-identical in build
configuration and param file – `diff` on both `submit.job` and `config.h` –
and finished in the same wall time. Writing a third of the data would not have.
The trace-volume figures elsewhere in this file came from `ls -l` on the
tarballs and are sound.

## \[2026-08-12 Wed\] Cluster cleanup: the run directories were emptied

Not a run. `/data/casch` had reached 94 of its 100 GB quota, with 47 GB of that
in `~/data/charm-stuff`, so everything already backed up off-cluster was
removed. `charm-stuff` is now 3.1 GB and the quota sits at 50.89 GB.

#### What went

The `work/` directory of every JUBE workpackage under `changa_bench`, 37 of
them, totalling 39 GB. Each one holds a full ChaNGa clone plus its
`trace_*.tar.gz`, which is why nine runs cost that much. Alongside them:
`phase03-ic/` (3.2G, Phase 0.3 is resolved and written up), `validate-phase/`,
`full128/`, `reftraces/`, `changa-smoke/`, `deta/`, and the superseded
`charmvz/` Python prototype.

#### What was kept, and why

The numbered run directories themselves survive with their
`configuration.xml`, `run.log`, `parse.log`, `timestamps` and
`workpackages.xml` – about 530K each. Two reasons, and the second is the one
that is easy to get wrong:

1.  The run IDs cited throughout this file still resolve to something.
2.  **JUBE picks the next run ID by scanning that tree.** Deleting the numbered
    directories outright would restart numbering at `000000` and collide with
    every ID recorded above. The next run continues at `000009`.

Also kept: `deps/` (2.5G) and the `charmvz-cpp` checkout with its
`builddir-kabre` (21M). `deps/` is the expensive half – the four Charm++ trees
and the PAPI install under `deps/prefix/`, which `bench.yml` reaches through
`CHARM_DIR` and `PATH`. No ChaNGa binary was lost by emptying the work
directories, because `bench.yml` compiles ChaNGa inside each work directory
from `src/` against that shared prefix; a new run rebuilds it.

`deps/build-papi-596177/` (1.3G) is build scratch whose output is already
installed into `prefix/` and can go if the quota tightens again.

#### What this means for re-running

`testcosmo/cube300.tbin` is tracked in the ChaNGa repo, so the initial
conditions were never at risk. A rerun of any cell above needs nothing that was
deleted. What cannot be recovered from the cluster is the **output** of a
previous run – if a figure or a number needs regenerating from run `NNNNNN`,
it comes off the backup or the run happens again.

## \[2026-08-26 Wed\] Both tracing sweeps regenerated; archive moved off-cluster

Not new science. The raw traces behind the `tracing` sweeps were deleted in
the 2026-08-12 cleanup; ahead of folding the CCGrid results into the thesis,
both sweeps were re-run so raw data exists again. The committed
`ccgrid2027/phase2/data` tables remain the authoritative source of every
published number – these runs are the statistically equivalent replacement
this file promised, not the runs those numbers came from.

**Numbering warning.** `changa_bench/` had been removed entirely, so JUBE
restarted at `000000`. The ids below are a new epoch and do **not** refer to
the 2026-08-07/08 runs of the same numbers recorded above, which no longer
exist on disk anywhere.

### What ran

| id       | tags                | jobs          | cells                         |
|----------|---------------------|---------------|-------------------------------|
| `000000` | `tracing cosmo`     | 605954-605956 | 20/40/80 PEs, 1/2/4 hosts     |
| `000001` | `tracing cosmo ppn` | 605957-605959 | 19/38/76 workers, 1/2/4 hosts |

Converted with the surviving `charmvz-cpp/builddir-kabre/charmvz` binary,
`-s GravityPhase`; each cell's `convert.log` sits beside its `out/`.
Trace volumes match the originals closely (default 2.6/4.0/6.8 GB, ppn
0.1/1.3/3.4 GB).

### Two traps on the way

- The cluster's JUBE install had lost its Python module (the launcher in
  `.local/bin` survived; the site-packages did not). Reinstalled as JUBE
  2.7.1 with `uv tool install git+https://github.com/FZJ-JSC/JUBE.git` –
  JUBE is not on PyPI, so `pip install JUBE` fails with "versions: none".
- The first submissions produced **six** workpackages per sweep instead of
  three: a comma had crept back into the `tracing+!overhead` postprocess
  block during a comment reflow, and JUBE split the parameter value there –
  exactly the trap this file's header documents. The half-scripts even
  looked plausible: one workpackage of each pair got only the comment half
  and would have archived nothing. Fixed in `cc3d457`; the broken runs were
  cancelled and their directories removed before resubmitting.

### Where the data is

Archived on the laptop under `/data/ccgrid/changa_bench/`, mirroring the run
layout: per cell the trace tarball, `cube300.physics.csv`, `job.out`,
`job.err`, `submit.job`, `convert.log`, and the full charmvz `out/`. Cluster
copies of tarballs and `out/` were deleted after verified transfer; quota
ended at 64.5 GB. `jube continue` was run for both ids, so JUBE reports them
finished.

## \[2026-08-27 Thu\] Cache-statistics layout experiment: two failures, then counting moved into ChaNGa

The CCGrid paper attributes part of the task-per-core layout's poorer
performance to amplified software-cache traffic. That was a hypothesis
argued from mechanism, not a measurement; the `cachestats` tag exists to
test it. One `kura` node, cube300, tracing configuration unchanged, three
repetitions per layout: default task-per-core (20 processes) against
`ppn` (one process, 19 workers + 1 comm thread).

#### Batch 1: `-DCOSMO_STATS=1` corrupts the task-per-core heap

Jobs 605984-605986 (task-per-core) died with `malloc(): corrupted top size` while loading cube300 and hung at the 90-minute limit; 605987-605989
(`ppn`) completed in about 1m50s. The legacy `COSMO_STATS` switch changes
tree-node object layout and is unusable for a controlled layout
comparison. The dependent collector 605990 was cancelled. Fix: a narrow
`-DCHANGA_CACHE_STATS=1` flag (ChaNGa `cb4f5f5b`, benchmarks `ea17d01`),
and one-node cachestats cells submit to `kura` instead of `kura-wide`
(`6b211f8`).

#### Batch 2: the library's `collectStatistics` aborts without `COSMO_STATS`

JUBE ids 4 and 5, jobs 606196-606201. All six exited within ~40 s of
submission, `mpirun` itself dying in under a second: every PE hit
`CmiAbort: Invalid call, only valid if COSMO_STATS is defined` inside
`CkCacheManager<KeyType>::collectStatistics`. The narrow flag made ChaNGa
call that entry, but its body is a `COSMO_STATS`-guarded template in
Charm++'s `CkCache.h` – without the guard the counters do not exist and
the method is a `CkAbort`. Compiling the guard on is exactly the layout
change batch 1 ruled out.

#### Fix: count on ChaNGa's side of the cache interface

ChaNGa `8c197465`: a per-PE `CacheStatsCollector` group tallies every
`requestData` call at ChaNGa's three call sites (node, gravity-particle,
smooth-particle caches); a call returning no data counts as a miss. The
tallies reduce through the always-compiled `CkCacheStatistics` reducer and
print in the format `parse_cache_stats.py` already parses. Only
`requests` and `misses` carry measurements; arrivals/local/max-stored
columns are structurally zero (see `docs/design-notes.md`). Benchmarks
`1ba7028` adopts the submodule; `c51d97a` makes the collector job call
`python3` (the unversioned `python` is a login-image-only spelling).

#### Batch 3: resubmitted

| JUBE id  | layout      | jobs          |
|----------|-------------|---------------|
| `000006` | taskpercore | 606286-606288 |
| `000007` | ppn19       | 606289-606291 |

Tags `cachestats cosmo tracing` (+ `ppn` for id 7), partition `kura`.
Collector 606292 runs `collect_cachestats.sh 000006 000007` under
`afterok` on all six and writes `changa/cachestats/000006-000007/`
(timings CSV, `cache_stats.csv`, JUBE result tables). Interpretation to
follow once it lands.

## \[2026-08-27 Thu\] Batch 3 results: the shared-cache layout issues zero cache requests on one host

All six runs completed clean: task-per-core in about 5m07s-5m10s of job
time, `ppn` in about 1m45s. Every workpackage has `cube300.physics.csv`,
its `trace_<job>_1_<tasks>.tar.gz` (verified: 20 resp. 19 `.log.gz` plus
`.sts` and `.projrc` inside), and no Projections flush warning. Artifacts
mirrored to the laptop under `/data/ccgrid/changa_bench/` and
`/data/ccgrid/cachestats/`.

#### Final cumulative counters (median of three reps, spread = (max-min)/median)

| layout      | node req   | node miss  | rate  | grav-part req | grav-part miss | rate  |
|-------------|------------|------------|-------|---------------|----------------|-------|
| taskpercore | 52,553,502 | 22,989,018 | 43.7% | 37,646,372    | 8,420,321      | 22.4% |
| ppn19       | 0          | 0          | –     | 0             | 0              | –     |

Spreads on the task-per-core counters are 0.13-0.70% across reps. The
smooth-particle cache is zero in both arms (no smoothing in this
configuration). The `ppn` zeros are genuine prints, not a parse artifact:
all 286 per-phase statistic blocks appear in each `job.err` with zero
counters. With one process per host on a single host, every tree node and
particle is process-local and ChaNGa's request paths never reach the
CkCache layer – the software-cache traffic of the task-per-core layout
(90M requests, 31M misses per run summed over both caches) is in its
entirety layout-induced.

Timing: simulation loop median 90.99s task-per-core (spread 5.0%) against
58.74s `ppn` (spread 0.5%), ratio 1.55. The tighter spread under the
shared layout also bears on the predictability claim.

#### Collector job failed; collection ran on the login node

606292 died at 0s with exit 126: the `jube` launcher's venv python
(`uv tool install` on the login image) does not exist as far as the
compute image is concerned – `bad interpreter` on
`.local/share/uv/tools/jube/bin/python`. Since all six runs were already
`COMPLETED`, the dependency had served its purpose and
`collect_cachestats.sh 000006 000007` was run directly on the login node
(light text processing only). A future dependent collector needs a jube
whose interpreter resolves on AlmaLinux 8, e.g. `uv tool install --python` a uv-managed build.

Separately, `jube analyse` fails on these runs with `Could not find <step ...> when using analyser "analyse"` – a pre-existing mismatch between
`bench.yml`'s analyser block and JUBE 2.7.1. No data depends on it:
`collect_timings.py` reads the same files ("the two agree by
construction") and produced `runs.csv` / `steps.csv` / `lb.csv` normally.

#### Interpretation for the CCGrid paper

The cache-amplification hypothesis is supported in a stronger form than
posed. The question was whether the task-per-core layout duplicates
remote fetches; the measurement is that on one host it performs 52.6M
node-cache requests where the shared layout performs none. This
substantiates the mechanism (per-process cache scope) directly. It does
not apportion the 1.55x timing difference among cache traffic, worker
count (20 against 19) and decomposition, and one host is the
extreme case: multi-host `ppn` still fetches across hosts. Claims in the
paper should state the measured traffic and its layout-exclusivity, not
a per-request cost attribution.

#### Archive mirrored; cluster tarballs deleted after verification

All six batch-3 workpackages are mirrored to the laptop under
`/data/ccgrid/changa_bench/00000{6,7}/` (trace tarball, physics CSV,
`job.out`, `job.err`, `submit.job`, plus the run-level `run.log` /
`configuration.xml` / `workpackages.xml`), alongside the collection CSVs
in `/data/ccgrid/cachestats/000006-000007/`. The first transfer attempt
was interrupted; the resumed rsync completed and every tarball matches
the cluster byte count exactly, with `gzip -t` spot checks passing. The
six cluster tarball copies were then deleted, following the 2026-08-26
practice; quota stands at 46.69 of 100 GB. The authoritative analysis
copies are committed in `ccgrid2027/cachestats/`.

## 2026-10-05 — exact particle snapshots for a 3D performance view

Authorized as a separate visualization rerun. Original headline tables
and ordinary JUBE definitions remain unchanged. Isolated source clone
from `8c1974657bf0f594d123e416ec93810228eb9897`, with the exact uncommitted
patch retained beside the run and a `git describe --dirty` version stamp.
Build script enables `-DCHANGA_VIZ_SNAPSHOTS` as well as Projections.

| Job    | Purpose                | Outcome   |
|--------|------------------------|-----------|
| 617868 | configure/build        | completed |
| 617869 | two-host traced run    | completed |
| 617870 | conversion + join      | completed |
| 617879 | guarded exporter build | completed |

Two exclusive `kura-wide` hosts; MPICH/GCC modules as in `bench.yml`;
one rank per host, `+ppn 19 +logsize 32000000`, 38 workers, 304 TreePieces.
cube300, 110592 particles, `nSteps=128`, `dEta=0.03`, `killAt=17`;
16 big steps, 285 phases. No trace-buffer flush or invalid-timing warning.

`emitSpatialSnapshot` gathers exact per-particle positions and owners
after the selected phase closes; Main writes serial CSV. Each of big
steps 1, 4, 8 and 16 has one rung-4 and one closing rung-0 snapshot:
phases 1/31, 77/92, 141/156, 269/284. Each snapshot contains all 110592
unique particle IDs. Fields also retain SFC key, PE, rung, mass,
velocity, acceleration, potential and simulation time.

Conversion on node-local scratch reconstructed 10830 phase/PE intervals.
The physics join covers all 86640 rows; pooled trace/load r=0.9951.
`ccgrid2027/phase2/build_spatial_views.py` validates all 884736 particle
observations against their exact phase's physics rows: populations,
active counts, owners and bounds match. Raw archive and small joined
tables are preserved at
`crescent-rose:/data/ccgrid-data/spatial-viz-20261005/`, with the 1.3 GB
trace tarball passing `gzip -t`. Cluster working directory is
`/data/casch/charm-stuff/spatial-viz-20261005/`; no old archives deleted.

Potential is not valid for inactive particles after migration: neither
GravityParticle's PUP path nor the compact shuffle representation carries
it, while initBuckets refreshes only the phase's active particles. The
initial raw snapshots include 53/1015/145 non-finite inactive potentials
in phases 1/77/141; finite inactive values can also be unsuitable. All
active potentials are finite. The viewer masks every inactive potential,
and all particles have refreshed potential in the rung-0 snapshots.
The local exporter was subsequently guarded to emit an unavailable
sentinel without reading inactive potential; original run provenance is
retained unchanged. See `tools/spatial-viz/verify-exporter.slurm` for the
compile check of that follow-up guard.

The snapshot collection and output occur outside GravityPhase brackets
but add work and can perturb scheduling. This is visualization evidence,
not a new overhead control or a replacement for original paper numbers.

## 2026-10-18 — Chapter 7 conversion reruns at charmvz-cpp ecf5385

Not new application runs. Every retained ChaNGa and LeanMD trace was
reconverted with one pinned converter (`charmvz-cpp`
`ecf5385bce58d377ac480006344dcd76d4296872`) so the thesis evaluation rests on
one revision. Scripts are in `tools/ch7-rerun/`; the thesis records the
results and their provenance in `master-thesis/thesis/scripts/ch7-provenance.md`
and `thesis/data/ch7-runs/`.

| Job | What | Outcome |
|---|---|---|
| 627329 | `cgroup-probe.sbatch`: does `--mem=2G` bind on `kura`? | no: `ConstrainRAMSpace=no`, 3 GiB touched under `--mem=2G` |
| 627365 | `build.sbatch`: pinned build plus uncompressed/Snappy/ZSTD-9 variants, conda gcc 16.1.0, Arrow 25.0.0 | 8/8 test suites pass |
| 627461 | `throughput.sbatch`: exclusive `kura-2a`, node-local `/tmp`, 10 traces x 3 runs (first cold via `posix_fadvise`), then codecs on 3 traces x 4 variants x 3 runs | completed; see below |

Inputs: the 2026-08-26 replacement sweeps (`000000`/`000001`, jobs
605954-605959; LeanMD jobs 605951-605953), plus `changa_smoke_598495`,
`kabre_1_80_GreedyLB_198101` and the 2026-08-14 LeanMD one-host trace
(job 600520). The default-layout one-host trace was read from the surviving
extraction in `changa_bench/000000/000000_run-program/work`; the rest were
staged under `/data/casch/charm-stuff/rerun-ch7/traces` and every staged file
was checked against the SHA-256 manifest before conversion (417 files).

Throughput: 235-258 thousand Execution rows/s; runs of a trace within 2.9%;
cold within 1% of warm. 76-worker trace (118.2 M executions) 465 s median,
17.4 GiB peak RSS; 20-process trace (88.5 M) 351 s, 10.6 GiB. Table contents of
all ten conversions are identical to the workstation build's (Arrow IPC
digests). Memory-limited runs could not be done here and ran on the
workstation (cgroup v2, `systemd-run --user`).

Codecs (smoke, LeanMD 80 PE, 20-process ChaNGa; 3 warm runs each): default
ZSTD output 2.53-2.62x smaller than uncompressed for +4.5-7.4% time; Snappy
1.52-1.53x for +2.7-5.4%; ZSTD level 9 only 0.9-1.4% smaller than default for
+32-45% time. Variants differ from the pinned tree only by the patches in
`master-thesis/thesis/data/ch7-runs/kabre-codec-*.patch`.

Cleanup: the staged traces under `rerun-ch7/traces` were deleted after the job
(quota); results were copied to the thesis repository first.

## 2026-10-18 — EQ3 overhead rerun at the traced sweep's ChaNGa commit

The 2026-08-08 overhead pair (JUBE runs 4/5 of that epoch) predates the
2026-08-09 ChaNGa bumps that added per-substep statistics, memory samples and
`HeapBytes`; every trace in the thesis carries them. Rerun so both match.

Private tree `/data/casch/charm-stuff/rerun-ch7/eq3`: `changa/bench.yml`
verbatim from `cc3d457` (the 2026-08-26 sweep's definition; later commits
changed the tracing configure line to `CXXFLAGS="$cache_stats_cxxflags"
./configure`, which sets an explicitly empty CXXFLAGS), `changa/src` cloned
from the shared checkout and checked out at `ce6d687` (reflog: the shared src
sat there 2026-08-09 18:13 to 2026-08-27 05:14), `deps` symlinked to the shared
tree. The shared checkout was not moved. Script:
`tools/ch7-rerun/submit_overhead.sh`.

| JUBE id (private tree) | tags | jobs |
|---|---|---|
| `000000` | `base cosmo ppn overhead` | 627629-627637 |
| `000001` | `tracing cosmo ppn overhead` | 627638-627646 |
| collector | `collect.sbatch` | 627647 |

`SBATCH_HOLD=1` did not hold the JUBE submissions, so the pending tracing jobs
were chained afterwards with `scontrol update Dependency=afterany:<prev>` to
keep at most one trace (up to 3.5 GiB) on Lustre; 627638 had already started.
All 18 completed, exit 0, no flush. Traced volumes 106M/1.4G/3.5G as in the
sweep. `jube continue` cannot run inside a compute job (the uv tool's
interpreter lives in a login node's /tmp); it was run on the login node.

Results (`ccgrid2027/overhead/analyse_overhead.py`): paired per-step loop
overhead +3.6/+4.5/+8.0% at 19/38/76 workers (August +3.5/+5.3/+6.4);
avgPred +1.2/-0.1/+2.1%; maxObjLoad +1.5/+1.8/+3.0%. Exit-time write 4.9-6.2,
23.1-76.8 and 114.1-175.2 s (August 4.9/22.6/29.9), and three of six one-node
runs spent 20-24 s in setup: Lustre was heavily loaded, so end-to-end ratios
are not meaningful for this session. Raw CSVs and the analysis output are in
`master-thesis/thesis/data/ch7-runs/eq3-*`; job records archived locally under
`/data/rerun-ch7/eq3/jube`. ChaNGa build trees were removed from the work
directories afterwards (job.out/err, submit.job and physics CSVs kept);
quota 88.9 GB.
