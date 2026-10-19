# LeanMD run log

Session log of actual `jube` invocations against LeanMD's `bench.yml`
on Kabré: what was submitted, whether it finished, and anything
unusual. See [bench.yml](bench.yml) for the benchmark definition itself
and [README.md](../README.md) for how the pieces of this repo fit together.

Entries dated before \[2026-08-07\] were written when this file was
`runs/leanmd.org` and the benchmark definition was `bench-leanmd.yml` at the
repo root. Their paths are left as they were recorded. One ChaNGa session
that had been logged here, \[2026-07-24 Fri\], moved to [changa/runs.md](../changa/runs.md) in that
same reorganization.

## \[2026-07-23 Thu\]

I've installed and added jube to the PATH variable

``` bash
jube --version
```

    JUBE, version 2.7.1

Let's check our queue just in case

``` bash
squeue -u casch
```

    JOBID PARTITION     NAME     USER ST       TIME  NODES NODELIST(REASON)

We first run the base version of the benchmarks, that is, without
using projections.

``` bash
jube run ../bench-leanmd.yml \
     --include-path /data/casch/JUBE/platform/slurm \
     --tag base
```

    ######################################################################
    # benchmark: leanmd
    # id: 0
    #
    #
    ######################################################################

    Running workpackages (#=done, 0=wait, E=error):
    000000000000000000000000000000000000000000000000000000000000 (  0/  3)

      |    stepname | all | open | wait | error | done |
      |-------------|-----|------|------|-------|------|
      | run-program |   3 |    0 |    3 |     0 |    0 |

    >>>> Benchmark information and further useful commands:
    >>>>       id: 0
    >>>>   handle: ../leanmd_bench
    >>>>      dir: ../leanmd_bench/000000
    >>>> continue: jube continue ../leanmd_bench --id 0
    >>>>  analyse: jube analyse ../leanmd_bench --id 0
    >>>>   result: jube result ../leanmd_bench --id 0
    >>>>     info: jube info ../leanmd_bench --id 0
    >>>>      log: jube log ../leanmd_bench --id 0
    ######################################################################

``` bash
jube continue ../leanmd_bench --id 0
```

    ######################################################################
    # benchmark: leanmd
    # id: 0
    #
    #
    ######################################################################

    Running workpackages (#=done, 0=wait, E=error):
    ########################################00000000000000000000 (  2/  3)

      |    stepname | all | open | wait | error | done |
      |-------------|-----|------|------|-------|------|
      | run-program |   3 |    0 |    1 |     0 |    2 |

    >>>> Benchmark information and further useful commands:
    >>>>       id: 0
    >>>>   handle: ../leanmd_bench
    >>>>      dir: ../leanmd_bench/000000
    >>>> continue: jube continue ../leanmd_bench --id 0
    >>>>  analyse: jube analyse ../leanmd_bench --id 0
    >>>>   result: jube result ../leanmd_bench --id 0
    >>>>     info: jube info ../leanmd_bench --id 0
    >>>>      log: jube log ../leanmd_bench --id 0
    ######################################################################

There is one job stuck because of resources, that's okay for now

``` bash
squeue -u casch
```

    JOBID PARTITION     NAME     USER ST       TIME  NODES NODELIST(REASON)
                595960 kura-wide leanmd_r    casch PD       0:00      4 (Resources)
                595958 kura-wide leanmd_r    casch  R       0:19      1 kura-1d.cnca
                595959 kura-wide leanmd_r    casch  R       0:19      2 kura-2a.cnca,kura-2b.cnca

Base version works. Now that we know that the base version is
working, we'll run the Projections version.

``` bash
jube run ../bench-leanmd.yml \
     --include-path /data/casch/JUBE/platform/slurm \
     --tag tracing
```

    ######################################################################
    # benchmark: leanmd
    # id: 1
    #
    #
    ######################################################################

    Running workpackages (#=done, 0=wait, E=error):
    000000000000000000000000000000000000000000000000000000000000 (  0/  3)

      |    stepname | all | open | wait | error | done |
      |-------------|-----|------|------|-------|------|
      | run-program |   3 |    0 |    3 |     0 |    0 |

    >>>> Benchmark information and further useful commands:
    >>>>       id: 1
    >>>>   handle: ../leanmd_bench
    >>>>      dir: ../leanmd_bench/000001
    >>>> continue: jube continue ../leanmd_bench --id 1
    >>>>  analyse: jube analyse ../leanmd_bench --id 1
    >>>>   result: jube result ../leanmd_bench --id 1
    >>>>     info: jube info ../leanmd_bench --id 1
    >>>>      log: jube log ../leanmd_bench --id 1
    ######################################################################

``` bash
jube continue ../leanmd_bench --id 1
```

    ######################################################################
    # benchmark: leanmd
    # id: 1
    #
    #
    ######################################################################

    Running workpackages (#=done, 0=wait, E=error):
    000000000000000000000000000000000000000000000000000000000000 (  0/  3)

      |    stepname | all | open | wait | error | done |
      |-------------|-----|------|------|-------|------|
      | run-program |   3 |    0 |    3 |     0 |    0 |

    >>>> Benchmark information and further useful commands:
    >>>>       id: 1
    >>>>   handle: ../leanmd_bench
    >>>>      dir: ../leanmd_bench/000001
    >>>> continue: jube continue ../leanmd_bench --id 1
    >>>>  analyse: jube analyse ../leanmd_bench --id 1
    >>>>   result: jube result ../leanmd_bench --id 1
    >>>>     info: jube info ../leanmd_bench --id 1
    >>>>      log: jube log ../leanmd_bench --id 1
    ######################################################################

It seems like this is stuck

``` bash
cat ../leanmd_bench/000001/000000_run-program/work/job.err
```

    + export OMP_NUM_THREADS=1
    + OMP_NUM_THREADS=1
    + module purge
    ++ /opt/Modules/3.2.10/bin/modulecmd bash purge
    + eval MODULEPATH=/opt/libs/modulefiles:/opt/tools/modulefiles:/opt/compilers/modulefiles:/opt/python/modulefiles:/opt/bioinf/modulefiles ';export' 'MODULEPATH;'
    ++ MODULEPATH=/opt/libs/modulefiles:/opt/tools/modulefiles:/opt/compilers/modulefiles:/opt/python/modulefiles:/opt/bioinf/modulefiles
    ++ export MODULEPATH
    + module load mpich/3.1.4-gcc-9.3.0 gcc/9.3.0
    ++ /opt/Modules/3.2.10/bin/modulecmd bash load mpich/3.1.4-gcc-9.3.0 gcc/9.3.0
    + eval CPATH=/opt/compilers/gcc-9.3.0/include:/opt/tools/mpich-3.1.4-gcc-9.3.0/include ';export' 'CPATH;INCLUDE=/opt/compilers/gcc-9.3.0/include' ';export' 'INCLUDE;INFOPATH=/opt/compilers/gcc-9.3.0/share/info' ';export' 'INFOPATH;LD_LIBRARY_PATH=/opt/compilers/gcc-9.3.0/lib64:/opt/compilers/gcc-9.3.0/lib:/opt/tools/mpich-3.1.4-gcc-9.3.0/lib' ';export' 'LD_LIBRARY_PATH;LIBRARY_PATH=/opt/compilers/gcc-9.3.0/lib64:/opt/compilers/gcc-9.3.0/lib:/opt/tools/mpich-3.1.4-gcc-9.3.0/lib' ';export' 'LIBRARY_PATH;LOADEDMODULES=mpich/3.1.4-gcc-9.3.0:gcc/9.3.0' ';export' 'LOADEDMODULES;MANPATH=/opt/compilers/gcc-9.3.0/share/man:/opt/tools/mpich-3.1.4-gcc-9.3.0/share/man/:/usr/share/man' ';export' 'MANPATH;MPI_BIN=/opt/tools/mpich-3.1.4-gcc-9.3.0/bin' ';export' 'MPI_BIN;MPI_FORTRAN_MOD_DIR=/opt/tools/mpich-3.1.4-gcc-9.3.0/lib' ';export' 'MPI_FORTRAN_MOD_DIR;MPI_HOME=/opt/tools/mpich-3.1.4-gcc-9.3.0' ';export' 'MPI_HOME;MPI_INC=/opt/tools/mpich-3.1.4-gcc-9.3.0/include' ';export' 'MPI_INC;MPI_LIB=/opt/tools/mpich-3.1.4-gcc-9.3.0/lib' ';export' 'MPI_LIB;MPI_MAN=/opt/tools/mpich-3.1.4-gcc-9.3.0/share/man' ';export' 'MPI_MAN;PATH=/opt/compilers/gcc-9.3.0/bin:/opt/tools/mpich-3.1.4-gcc-9.3.0/bin:/home/casch/.local/bin:/usr/bin:/bin:/sbin:/usr/sbin:/usr/local/bin:/usr/local/sbin' ';export' 'PATH;_LMFILES_=/opt/tools/modulefiles/mpich/3.1.4-gcc-9.3.0:/opt/compilers/modulefiles/gcc/9.3.0' ';export' '_LMFILES_;'
    ++ CPATH=/opt/compilers/gcc-9.3.0/include:/opt/tools/mpich-3.1.4-gcc-9.3.0/include
    ++ export CPATH
    ++ INCLUDE=/opt/compilers/gcc-9.3.0/include
    ++ export INCLUDE
    ++ INFOPATH=/opt/compilers/gcc-9.3.0/share/info
    ++ export INFOPATH
    ++ LD_LIBRARY_PATH=/opt/compilers/gcc-9.3.0/lib64:/opt/compilers/gcc-9.3.0/lib:/opt/tools/mpich-3.1.4-gcc-9.3.0/lib
    ++ export LD_LIBRARY_PATH
    ++ LIBRARY_PATH=/opt/compilers/gcc-9.3.0/lib64:/opt/compilers/gcc-9.3.0/lib:/opt/tools/mpich-3.1.4-gcc-9.3.0/lib
    ++ export LIBRARY_PATH
    ++ LOADEDMODULES=mpich/3.1.4-gcc-9.3.0:gcc/9.3.0
    ++ export LOADEDMODULES
    ++ MANPATH=/opt/compilers/gcc-9.3.0/share/man:/opt/tools/mpich-3.1.4-gcc-9.3.0/share/man/:/usr/share/man
    ++ export MANPATH
    ++ MPI_BIN=/opt/tools/mpich-3.1.4-gcc-9.3.0/bin
    ++ export MPI_BIN
    ++ MPI_FORTRAN_MOD_DIR=/opt/tools/mpich-3.1.4-gcc-9.3.0/lib
    ++ export MPI_FORTRAN_MOD_DIR
    ++ MPI_HOME=/opt/tools/mpich-3.1.4-gcc-9.3.0
    ++ export MPI_HOME
    ++ MPI_INC=/opt/tools/mpich-3.1.4-gcc-9.3.0/include
    ++ export MPI_INC
    ++ MPI_LIB=/opt/tools/mpich-3.1.4-gcc-9.3.0/lib
    ++ export MPI_LIB
    ++ MPI_MAN=/opt/tools/mpich-3.1.4-gcc-9.3.0/share/man
    ++ export MPI_MAN
    ++ PATH=/opt/compilers/gcc-9.3.0/bin:/opt/tools/mpich-3.1.4-gcc-9.3.0/bin:/home/casch/.local/bin:/usr/bin:/bin:/sbin:/usr/sbin:/usr/local/bin:/usr/local/sbin
    ++ export PATH
    ++ _LMFILES_=/opt/tools/modulefiles/mpich/3.1.4-gcc-9.3.0:/opt/compilers/modulefiles/gcc/9.3.0
    ++ export _LMFILES_
    + export LD_LIBRARY_PATH=/data/casch/charm-stuff/charm-benchmarks/deps/prefix/lib:/opt/compilers/gcc-9.3.0/lib64:/opt/compilers/gcc-9.3.0/lib:/opt/tools/mpich-3.1.4-gcc-9.3.0/lib
    + LD_LIBRARY_PATH=/data/casch/charm-stuff/charm-benchmarks/deps/prefix/lib:/opt/compilers/gcc-9.3.0/lib64:/opt/compilers/gcc-9.3.0/lib:/opt/tools/mpich-3.1.4-gcc-9.3.0/lib
    + export PKG_CONFIG_PATH=/data/casch/charm-stuff/charm-benchmarks/deps/prefix/lib/pkgconfig:
    + PKG_CONFIG_PATH=/data/casch/charm-stuff/charm-benchmarks/deps/prefix/lib/pkgconfig:
    + export PATH=/data/casch/charm-stuff/charm-benchmarks/deps/prefix/bin:/opt/compilers/gcc-9.3.0/bin:/opt/tools/mpich-3.1.4-gcc-9.3.0/bin:/home/casch/.local/bin:/usr/bin:/bin:/sbin:/usr/sbin:/usr/local/bin:/usr/local/sbin
    + PATH=/data/casch/charm-stuff/charm-benchmarks/deps/prefix/bin:/opt/compilers/gcc-9.3.0/bin:/opt/tools/mpich-3.1.4-gcc-9.3.0/bin:/home/casch/.local/bin:/usr/bin:/bin:/sbin:/usr/sbin:/usr/local/bin:/usr/local/sbin
    + sed 4d Makefile -i
    + sed 4iCHARMBASE=/data/casch/charm-stuff/charm-benchmarks/deps/prefix/charm-projections Makefile -i
    ++ pkgconf --libs papi
    + make projections 'OPTS=-I/data/casch/charm-stuff/charm-benchmarks/deps/prefix/include -L/data/casch/charm-stuff/charm-benchmarks/deps/prefix/lib -lpapi ' -j
    + JUBE_ERR_CODE=0
    + '[' 0 -ne 0 ']'
    + mpirun -np 20 ./leanmd.prj 10 10 10 100 20 20 +logsize 32000000

## \[2026-08-14 Fri\] LeanMD does not run on the current Charm++

Attempted the first traced LeanMD run since the SMP Charm++ rebuild, as the
generality check for the CCGrid paper. It does not run, and has probably
not run since that rebuild.

LeanMD segfaults in `ConverseInit`, inside `MPI_Comm_dup_with_info`,
before any application code executes. Isolated by controlled comparison,
one variable at a time:

| Configuration                                     | Result             |
|---------------------------------------------------|--------------------|
| Instrumented LeanMD, 2 hosts, 8 ranks             | segfault           |
| Pristine upstream LeanMD, same                    | identical segfault |
| Pristine, 1 host, 4 ranks                         | identical segfault |
| Pristine against `charm-changa-projections`       | identical segfault |
| Pristine with `+ppn 1` (this Charm++ is SMP)      | identical segfault |
| Plain `leanmd` target on `charm-base`, no tracing | identical segfault |
| ChaNGa on `charm-changa-projections`              | runs normally      |

Jobs 600496 through 600501. So it is not the instrumentation, not the node
count, not the Charm++ variant, not the missing `+ppn`, and not tracing.
Charm++ is sound: ChaNGa runs on the same build.

The instrumentation itself builds clean and is committed to
`caschb/leanmd` branch `thesis-instrumentation`. It has never produced a
trace, and the commit message says so.

Next step for whoever picks this up: bisect Charm++ versions, or build
LeanMD against something close to the CARLA-era Charm++. The traces behind
that paper carry job IDs around 198000 against today's 600000. Do not
start by re-examining the instrumentation – it is excluded by the
pristine-source rows above. See `docs/design-notes.md`, "LeanMD does not
currently run on this Charm++".

## \[2026-08-14 Fri\] Follow-up: the segfault above was a local test-script bug

The entry above is wrong and is left as written, per this file's own rule
against rewriting a dated record; this is the correction.

Every configuration in that elimination table was launched from ad hoc
scripts, not `bench.yml`, and every one of those scripts loaded
`gcc/12.4.0 openmpi/4.0.5`. `deps/prefix`'s Charm++ is built against
`mpich/3.1.4-gcc-9.3.0` (`bench.yml` loads it correctly; grep the `module load` line in either program's `bench.yml`). MPICH and OpenMPI are
ABI-incompatible, so launching an MPICH-linked Charm++ under OpenMPI's
`mpirun` was expected to crash exactly where it did, in
`MPI_Comm_dup_with_info`, on the first real MPI call – and to do so
identically across every variation, since none of the six varied the one
thing that mattered. Rebuilt and reran under the correct module (job
600508): LeanMD ran 20 steps, passed its own energy-conservation check,
and exited cleanly. ChaNGa's earlier "runs normally" control was not
special – it happened to always be launched through `bench.yml`, and
so happened to always get the right module.

Two further, real bugs surfaced once LeanMD was actually running – see
`docs/design-notes.md`, "the `LeanMD does not run` segfault was a local
test-script bug" – both in the domain-CSV flush, both silent (a
`CkExit()` race that dropped the flush's reduction with no error, and a
macro that never reached the `.ci` file's own translation step so the
flush code was never compiled in at all). Fixed in the same session; a
clean rerun (job 600519) wrote all 1280 rows to `leanmd.domain.csv` and
exited normally. LeanMD is unblocked as the generality check.

## \[2026-08-26 Wed\] Tracing sweep regenerated; archive moved off-cluster

The raw traces of the 2026-08-14 `tracing` sweep (jobs 600520-600522) were
deleted in cluster cleanups; the sweep was re-run so raw data exists again,
alongside the ChaNGa regeneration of the same day (see
`../changa/runs.md`). The committed `ccgrid2027/phase2/data/leanmd*` tables
remain the authoritative source of the paper's and the thesis's numbers.

**Numbering warning.** `leanmd_bench/` had been removed entirely, so JUBE
restarted at `000000`. This id is a new epoch; it is not the 2026-08-14 run
`000000` that produced jobs 600520-600522.

Run `000000`, tag `tracing`, jobs 605951-605953: 20/40/80 PEs on 1/2/4
hosts, 10x10x10 cells, 100 steps, tarballs 0.8/0.85/0.85 GB. Converted with
`charmvz-cpp/builddir-kabre/charmvz` (default `-s SimulationStep` split).

Archived on the laptop under `/data/ccgrid/leanmd_bench/`: per cell the
trace tarball, `leanmd.domain.csv`, `job.out`, `job.err`, `submit.job`,
`convert.log`, and the full `out/`. Cluster copies of tarballs and `out/`
were deleted after verified transfer; `jube continue` was run, so JUBE
reports the run finished.

## \[2026-10-06 Tue\] Placement intervention pilot launched on node-local scratch

User authorized up to four Kabré nodes for testing. Isolated experiment code
and generated snapshot live in `../ccgrid2027/experiments/leanmd-placement/`;
`leanmd/src` remains unchanged. Original fixed-window placement is compared
with a deterministic six-coordinate Compute hash; automatic balancing is
suppressed in both arms. Original and reversed particle-count ramps are built.

Build job `618044` completed successfully (46 seconds), using the installed
MPICH 3.1.4 / GCC 9.3 toolchain and copied Charm++/PAPI dependencies in
compute-node `/tmp`. Build archive (23,763,038 bytes) is preserved at
`/data/casch/ccgrid2027/leanmd-placement/20261006-pilot1-build.tar.gz`.

Two-node preliminary pilot `618047` precedes four-node pilot `618045` via
`afterany:618047`, so allocations never exceed four concurrent nodes. The
preliminary pilot tests 20/40-PE endpoints; the full pilot tests 20/80 and a
four-host 20/30/38/40/60/80-PE diagnostic sweep. Five randomized clean timing
pairs at each endpoint, separate Projections/domain/kernel diagnostics, and
reversed-ramp holdouts. Short 20/10-step runs are testing, not final paper data.

Run scratch is `/tmp/casch-leanmd-placement-pilot-<jobid>` on each node.
Per-node archives go to `/data/casch/ccgrid2027/leanmd-placement/`, or
`/work/casch/ccgrid2027/leanmd-placement/` if /data cannot accommodate them.
Source/manifests, stage logs and receipts are under
`/data/casch/ccgrid2027/leanmd-placement/staging/20261006-pilot1/`.
See `../ccgrid2027/notes/leanmd-placement-pilot-2026-10-06.md` for outcomes.

Outcome update: `618047` completed all 40 runs (4m11s, exit 0). Exact
Compute mapping and paired candidate/accepted work checks passed. Five clean
pairs gave original/hash time ratios 0.9908 at 20 PEs and 1.1685 at 40 PEs
(about 14.4% less time at 40 PEs). Single-allocation short-run pilot only.

Initial raw Projections output went beside the absolute binary path and was
overwritten between diagnostics; per-run CSVs and timings were preserved.
Corrected with explicit `+traceroot` and reran 14 diagnostic cases in job
`618048` (1m52s, exit 0). Compute-node archive verifier `618049` checked
SHA-256, mapping, work equality and all 384 rank logs plus 14 STS/PROJRC
pairs (8s, exit 0). Recovery archives (718,170,010 and 514,358,926 bytes)
are in `/data/casch/ccgrid2027/leanmd-placement/` under names
`20261006-pilot1-618048-kura-2b.cnca.tar.gz` and
`20261006-pilot1-618048-kura-2c.cnca.tar.gz`.

The four-node `618045` remains queued for resources, now sequenced after
`618049`; its runtime runner has the trace-path correction. Dependent verifier
`618051` will validate its archives after it exits. Results and small summary
are automatically retained in /data, with /work fallback for archive capacity.

## \[2026-10-12 Mon\] Four-node placement pilot completion verified

Jobs `618045` and `618051` had completed successfully on October 6, at
18:55:18 and 18:55:29 cluster time (4m20s and 11s, both exit 0). Retrieved
summary and archive-validation JSONs to `ccgrid2027/experiments/leanmd-placement/results/`.
All 44 runs passed; exact placement, energy and paired scientific work checks
passed. Eighteen diagnostic runs have 744 rank logs and complete STS/PROJRC.
SHA-256 checks passed for all four node archives, totaling 1,684,009,991 bytes,
under `/data/casch/ccgrid2027/leanmd-placement/`; /work fallback was unnecessary.

Five paired 80-PE clean runs give original/hash geometric mean time ratio
1.3920 (about 28.2% less time with hash), versus 0.9862 at 20 PEs (hash about
1.4% slower). Fixed-four-host 80-PE diagnostic kernel max/mean falls from
1.5687 to 1.1646. Candidate-work forecasts match measured sums/max/mean exactly.
Reversed-ramp single 80-PE clean pair is 3.381489s versus 2.858319s (15.5%
less time); no replication claim. Short pilot runs need independent allocations
and longer validation before paper speedup claims. No new runs submitted.

## [2026-10-17 Sat / 2026-10-18 Sun Paris] Grid'5000 environment bootstrap

User authorized conservative environment setup through `nancy.g5k`. Used the
`ufrgs` Bronze group, default queue, one whole gros node at a time. Pinned
Charm++ v8.0.0 (`c92494d89be08e1f4c1d556da34ac74b5bd2eb0f`) and LeanMD
`a8f7dca0cd7b8fa96788db1adda92677a4c4ca08`; program source remains unchanged.
Builds ran in compute-node `/tmp`, four compiler jobs maximum, without root or
package installation. Setup code and full attempt log are in
`../ccgrid2027/experiments/grid5000/ENVIRONMENT.md`.

Jobs 6978802/6978803 exposed missing compute-node MPI and an incompatible GCC
12/Open MPI dependency chain. Noop diagnostic reservation 6978804 was canceled
without a build. Normal allocation 6978805 built successfully with pinned site
module release 20261002, GCC 14.3.0, Open MPI 4.1.6 and zlib 1.3.1. Non-SMP MPI,
PAPI off; use numeric `TRACING=1` and `ZLIB=1`. Explicit Open MPI shared-memory/TCP
transport avoids the default unsupported openib probe. Clean LeanMD and four
GreedyLB cycles passed on two physical cores with 4^3 Cells. Initial trace setup
errors and buffer-flushing diagnostics were preserved as failed/invalid evidence.

Fresh-allocation checks 6978806 and 6978807 restored the installation at new
paths and compiled/ran a Charm++ example. Final job 6978807 also ran traced
LeanMD with a 1,000,000-entry per-PE buffer: two gzip logs, STS/PROJRC, 1,588,929
run bytes, no flush warnings. These are setup checks, not performance results.

Final archive on crescent-rose:
`/data/ccgrid2027-grid5000/setup/20261018-environment03/environment-6978807.tar.gz`
(13,436,742 bytes), SHA-256
`0c407efd179c603af2327df342b5ec2f335d761169ee3f98535fecab0728af93`.
Local receipt verifies checksum, gzip integrity and smoke outcomes. Approximately
4.2 physical core-hours across all six sequential setup reservations. All
allocations ended; Nancy usage-policy checks reported no flagged jobs. No
campaign/holdout or multi-node application execution was performed.

## [2026-10-17 Sat / 2026-10-18 Sun Paris] Two-node Grid'5000 compatibility check

Job 6978817, ufrgs/default, two whole gros nodes (80 and 84), 68 seconds,
approximately 0.68 physical core-hours, exit 0. Four non-SMP MPI workers, two
per host, with distinct physical-core bindings. Pinned environment from job
6978807. Builds/runs were node-local, no root or package installation.
Isolated compatibility sources are in `../ccgrid2027/experiments/grid5000/`;
upstream source and campaign inputs remain unchanged.

Six tiny 4^3-Cell, 14-step diagnostic cases crossed original/concentrated startup
placement with off/GreedyLB/audited MetisLB. Concentration put Computes on PE 0
solely to exercise migration. No full traces, held-out configurations or timing
claims. MPI broadcast/ring/reduction and binding checks passed. All cases kept
2,432 unique expected Computes, 14 kernel entries each, equal candidate/accepted
work per object and aggregate, and matching endpoint energies (relative 1e-9,
absolute 1e-25). Enabled modes completed four balancing cycles.

GreedyLB preserved Cells and demonstrated cross-host Compute migration (4,853
normal and 4,935 concentrated migration events). MetisLB was rejected: multicast
records were collected but its partitioner received zero-edge graphs; it also
moved fixed Cells (216 normal / 212 concentrated events). These are diagnostic
compatibility findings, not unique-object counts or performance results.

Verified per-node archives total 7,379,747 bytes under
`/data/ccgrid2027-grid5000/compatibility/20261018-pilot01/` on crescent-rose,
with checksums, manifests, extracted evidence and summary.json. See
`../ccgrid2027/experiments/grid5000/COMPATIBILITY.md` for methods and the unresolved
communication-aware-arm gate. Allocation ended; Nancy policy check was clear.

## [2026-10-17 Sat / 2026-10-18 Sun Paris] Fixed-object multicast baseline

Source inspection did not establish a safe stock multicast-aware replacement
for rejected MetisLB: ZoltanLB's hypergraph path lacks fixed-object enforcement
and normalizes using unicast weights absent here. It was not built or run.
Prepared explicitly custom PinnedMulticastGreedyLB v1 using runtime load and
multicast sender-recipient byte weights, fixed-object constraints, a load-only
greedy initialization and two bounded cut-reducing refinement sweeps. It uses
no domain predictor and is not stock GreedyLB/MetisLB. Full policy and limits:
`../ccgrid2027/experiments/grid5000/pinned-multicast/README.md`.

Job 6978822 stopped after 29 seconds at compilation because of a missing custom
module header include path; no application runs. Fixed the include path and
repeated in job 6978823: two whole gros nodes (80/84), four non-SMP workers,
69 seconds, exit 0. Combined actual allocation approximately 0.98 physical
core-hours. All builds and application work ran on reserved nodes; no root,
new package, full traces or holdouts. Both jobs ended.

The successful repeat crossed original/concentrated startup with off,
GreedyLB and PinnedMulticastGreedyLB. All six 4^3-Cell, 14-step cases retained
2,432 unique expected Computes, exact per-object work and energy matches
(relative 1e-9, absolute 1e-25). Each enabled case completed four balancing
cycles. No fixed Cells moved. The custom baseline used nonzero multicast
recipient graphs and reduced cut from its own greedy initialization in all
eight calls while respecting its load cap. It recorded 2,479 normal / 3,407
concentrated cross-host Compute migration events; these are repeated events,
not unique objects or a speedup result. Counterfactual communication fixtures
passed locally with sanitizers and on the reserved-node pinned environment.

Candidate compatibility accepted; full nine-arm, timing, exact-worker-layout
and storage pilot gates remain. Successful per-node archives total 7,441,870
compressed bytes under
`/data/ccgrid2027-grid5000/compatibility/20261018-pinned02/`; failed-build
archives total 29,113 bytes in sibling `20261018-pinned01/`. Both have verified
checksums, source/analysis snapshots and scheduler accounting. Redundant remote
archives removed only after local verification. Nancy policy check was clear.

## [2026-10-17 Sat / 2026-10-18 Sun Paris] Nine-arm Grid'5000 pilot and exact runtime binding

Prepared isolated runtime-selectable upstream/hash/global-cyclic maps in one
executable; the October hash function is unchanged. The cyclic ordinal was
independently verified as a bijection over the created identities. CellMap and
fixed flags, force kernels, particle initialization and neighbor identities
remain unchanged. Main starts timing before loop dispatch and stops after both
array energy reductions, before triggering separate CSV export methods. Added
completion counters are serialized across Compute migration.

Job 6978830 stopped after 33 seconds at compilation because the map selector's
shared extern declaration was missing; no probes or application runs. Corrected
the isolated header and reran in 6978832 on four whole gros nodes (26/71/80/84),
four non-SMP workers, one per host. Actual allocation 133 seconds, exit 0.
All nine startup/balancing combinations passed at 4^3 Cells and 26 steps,
balancing enabled at 3/6/.../24. Three additional upstream cases at 24 steps
checked final-step balancing completion against the disabled reference.

All twelve cases retained 2,432 expected Computes, exact per-object work,
matching endpoint energies (relative 1e-9, absolute 1e-25), fixed Cell placement,
particle-count conservation and correct initial maps. Every Cell and Compute
completed eight balancing returns in enabled runs. Migration counters agreed
with independent move messages; both enabled policies demonstrated cross-host
Compute migration for all three startup maps. Timer/output ordering passed.
Step 20's particle-transfer path executed, but there were no net per-Cell count
changes; actual redistribution still needs longer development runs. Diagnostic
times are not performance measurements. No full traces or held-out LeanMD runs.

MPI-only probes passed at 4/32/37/38/39/64 ranks. Actual Charm++ group-affinity
probes then passed those same PE counts in job 6978843 (38 seconds, exit 0),
including asymmetric host-slot layouts. One physical core per worker, at most
16 workers per host; four threads per process shared its core affinity, with
no overlap between worker ranks. Prior probe 6978842 stopped after 33 seconds
because CkAssert compiled out system calls placed inside its expressions;
fixed to call/check them explicitly. No application workload in either probe.

All four allocations ended, actual total 4.74 physical core-hours. Verified
compressed archives total 19,359,393 bytes, including both failures, under
`/data/ccgrid2027-grid5000/pilot/20261018-{nine01,nine02,charm-affinity01,charm-affinity02}/`.
Receipts, exact source/analysis snapshots, extracted evidence and final scheduler
accounting are retained. Redundant remote archives removed only after checksum
verification. Nancy usage-policy check clear. Methods and reproduction:
`../ccgrid2027/experiments/grid5000/NINE-ARM-PILOT.md`.
Clean/traced overhead, longer/larger development and storage enforcement remain
before campaign freeze. Benchmark submodule sources were not edited.


## [2026-10-17 Sat / 2026-10-18 Sun Paris] Grid'5000 ramp sizing, trace controls and incomplete development matrix

Prepared isolated clean, work-diagnostic and Projections builds with identical
physics/maps and the verified cached loop timer. Suppressed repeated diagnostic
printouts; added actual particle-transfer counts and single-writer compact Cell
CSV collection after the timer. Benchmark source submodules were not edited.
The existing unrelated ChaNGa submodule work was preserved.

Job 6978848 failed compilation before workloads because a clean-build ctor
initializer referenced guarded diagnostic fields. Fixed the isolated guard.
Job 6978850 accepted six small 256-step calibrations, then failed collection of
a larger run when concurrent rank stdout interleaved mid-line. Replaced those
rows with a single-writer concat CSV and a completion handshake. Job 6978853
accepted all eight sizing cases, but its first full-size trace flushed the
one-million-entry buffer; the complete acquisition was therefore not accepted.
All earlier failures, successful prefixes and flushed traces remain archived,
with their exclusions recorded rather than silently pooled.

The accepted calibration combines eight independently valid sizing cases from
6978853 and fifteen complete tracing-control cases from 6978857. Executable
hashes match across the two allocations. The 10^3-Cell, 256-step calibrations
observed 16,876 particle transfers; loop times were 60.67-71.39 seconds. At 64
workers, 16^3 Cells / 86 steps took 82.58 seconds and 20^3 took 161.47 seconds.
The recorded development-only rule selects 16^3 Cells (155,648 Computes).
These larger sizing probes observed no particle transfers.

Fixed clean schedules are 218 small steps, balancing at 53/106/159/212, and 86
large steps, balancing at 20/40/60/80. Both include six steps after the final
call, the same schedule for both enabled modes, and the same step count for all
startup maps at each size. Two randomized blocks per anchor were serialized
before submission. Slow valid runs are retained; the sizing target is not an
exclusion threshold.

Tracing controls used 26 steps, 38 workers, calls at 4/10/16/22 and a corrected
4,194,304-entry per-PE buffer. All nine retained seed/control traces passed full
gzip/step coverage checks without flushing. Two alternating clean/traced pairs
per balancing mode gave loop-time ratios 1.019-1.039, an exploratory result
within one allocation. Converter semantics and output amplification remain
separate gates. Verified accepted tracing-control archives total 1,508,808,400
compressed bytes, not an estimate of final campaign trace volume.

The local locked 300-GiB ledger, node/run/export byte caps, memory/free-space
watchers and forced byte-limit abort of a real MPI launch passed. Sampling has
overshoot and is not a filesystem quota. The controller checks for leftover
application processes. Shared home is capped at 5 GiB; traces stay node-local.
All builds, scans, compression and application execution ran on reserved nodes.

Job 6978860 planned 72 clean runs plus twelve ten-step initial-work diagnostics
on four whole gros nodes (8/80/84/95). Eleven clean cases passed independent
checks. Case twelve, 64-worker upstream/GreedyLB, reported heap corruption on
multiple ranks while MPI stayed alive. The exact MPI process group was stopped;
the controller preserved return code 1, checked for leftovers, exported all four
nodes and exited. The complete matrix is rejected. All four archives passed
checksums and archive integrity; compressed size 21,915,976 bytes.

Engineering job 6978869 (four gros hosts 26/71/8/80) instrumented the application
and unchanged pinned TreeLB source with AddressSanitizer. The same configuration
passed scientific checks without reproducing the fault. This is not a timing
sample or proof of resolution. Job 6978871 adds multicast/reduction memory
checking and schedules two original-executable repeats, stopping on failure.
It remains queued, estimated October 18 10:29 Paris / 02:29 Costa Rica; maximum
thirty minutes. No validation or full-matrix retry is admitted while the fault
is unresolved.

Six completed reservations used 61.88 physical core-hours including setup,
failed execution and exports; the queued job currently has no allocation.
Verified campaign data occupies about 3.94 GiB on crescent-rose. The local
40-GiB reservation remains active through queued-job preservation. Redundant
remote archives from completed attempts were removed only after local stream
checksum/gzip checks and safe extraction, retaining manifests and receipts.
Home uses about 49 MiB. Nancy usage-policy check at 06:02 Paris: no jobs flagged.

All records are under `/data/ccgrid2027-grid5000/development/` with immutable
input bundles, source/analysis snapshots, summaries and scheduler accounting.
Current handoff: `active-work.json`; methods/results in
`../ccgrid2027/experiments/grid5000/DEVELOPMENT{,-RESULTS}.md`.
No 37/39-worker LeanMD, hotspot/control or eight/sixteen-host workload ran.
Model fitting, converter checks, input construction and validation/source/model
freeze remain pending. No manuscript or approved thesis objective was changed.


## [2026-10-18 Sun] Collected Grid'5000 corruption follow-up 6978871

Job 6978871 ran earlier than its queue estimate: October 17 23:51:39-23:55:15
Costa Rica / October 18 07:51:39-07:55:15 Paris. Four whole gros hosts
(104/26/8/80), 216 seconds, 4.32 physical core-hours, exit 1. The expanded
application/TreeLB/multicast/reduction ASAN case passed independent scientific
checks. The first original-executable repeat reproduced heap corruption after
the first GreedyLB decision; the controller stopped it after 19.77 seconds,
checked for leftovers, preserved the failure and skipped the final repeat.
No storage or memory safeguard violation was reported. A successful ASAN case
does not resolve the original fault or count as a performance sample.

Resolved abort frames include CmiAlloc and MPI PumpMsgs; other captured stacks
include multicast forwarding. This identifies detection/allocation context,
not the invalid write or root cause. No fix is claimed. The full development
matrix remains rejected and held-out acquisition remains pending.

All four archives passed local SHA/gzip integrity and safe extraction checks;
compressed total 48,485,948 bytes under
`/data/ccgrid2027-grid5000/development/20261018-memory-debug02/`.
Exact sources/binaries, stdout/stderr, scheduler accounting, independent summary
and `diagnosis.json` are retained. Remote archive duplicates were removed only
after verification. The 40-GiB ledger reservation is released after collection.
No jobs remain queued/running; no new jobs were submitted during collection.
Seven completed development reservations total 66.20 physical core-hours.
The current policy/storage check is archived in `development/last-policy-storage-check.txt`.

## 2026-10-18 — Kabré multicast/reduction corruption diagnosis and manual handoff

Cross-environment native diagnostic 627262 reproduced the original 64-worker,
four-host, 10^3-Cell ramp/upstream GreedyLB heap corruption in plain/debug
executables; disabled balancing passed. Plain/debug .text sections matched.
Native control job 627304 completed eleven cases: accounting off still failed;
DummyLB passed; +LBSyncResume passed original/checked 64-step and checked
218-step cases. Successful equal-length cases matched per-Cell final particles,
particles sent and endpoint energies, with expected Cell placements, transfers
and LB returns. No application bounds assertion or native filesystem guard fired.
These are engineering observations, not accepted performance samples or holdouts.

Earlier build attempts 627193/627204 failed before application work because of
CMake/libssl incompatibility. Build 627220 passed using system /usr/bin/cmake.
Run 627227 failed in SSH preflight; no LeanMD ran and only one node archive
was retained. Later runs corrected host-key handling and SSH stdin consumption.
Historical tool evidence from 627262 found an empty-recipient accounting invalid
read in LBCommData::compute_key; this is not proof of the later corruption's
cause. After the user prohibited memory inspectors, planned attempt05 was
abandoned without submission, and all agent-run diagnostics were native only.

A candidate SDAG buffered-message reference-restoration patch was prepared in an
isolated Charm copy; benchmark/dependency submodules were not modified. Runtime
build 627305 compiled/installed but failed at a later relative archive checksum
path; dependent 627308 was cancelled. Corrected build 627309 reused that runtime
and passed. Test 627310 was pending for resources when the user requested a manual
handoff; it was cancelled before execution. The candidate remains untested.

Artifacts: /data/ccgrid2027-grid5000/diagnostics/kabre/20261018-kabre{03,04,06,07,08}.
All produced build archives and the four-node archives of 627262/627304 passed
local SHA256, gzip and safe-extraction checks. Attempt03/07 remote build origins
remain for their downstream symlinks; no old cluster data was deleted. Final
Kabré usage 87.96GiB against the 100GiB working quota; no queued/running jobs.
The shared 10GiB local reservation was released after preservation. Methods,
source patch, native controls and results are in ccgrid2027/experiments/
leanmd-multicast-debug/. manual-debug.sbatch is a syntax-checked, unexecuted
user-run starter supporting native/sync/Memcheck. The user now permits
instructions for their own memory-tool runs. No campaign freeze or full matrix
acceptance follows from this handoff.

## 2026-10-18 — Kabré corruption root cause: SDAG buffered-message migration

Root cause established in the pinned Charm++ runtime (c92494d), not in LeanMD.
An array element that migrates while an entry message is buffered in SDAG gets
the message back with one reference fewer than generated code releases: CEntry
and the MsgClosure constructor each add a reference (3 with the user's), but
MsgClosure::pup restores only the closure reference on a fresh CkPupMessage copy
(2). After the user's delete and the generated _when_*_end CmiFree, ~MsgClosure
frees an already-freed block and corrupts glibc metadata. Default asynchronous
resume after GreedyLB lets resumed Cells send to Computes not yet migrated.

Evidence. A deterministic reproducer (no multicast, LB or timing; job 627663,
one node, 2 PEs) aborts natively with the original runtime and Memcheck shows
the invalid read in CmiFree <- ~MsgClosure <- ~Buffer <- generated _when_1,
block freed by _when_1_end and allocated by CkPupMessage <- MsgClosure::pup <-
CkLocMgr::immigrate. With the candidate sdag.h patch (one CkReferenceMsg per
buffered MsgClosure on Dependency::pup unpack) it passes natively and under
Memcheck. LeanMD job 627659 (frozen attempt 08, 64 workers, 4 exclusive hosts):
original GreedyLB 64 corrupted in the same allocation; candidate GreedyLB with
default resume passed 64x2 and 218x2 with the restore path logged (>=256
messages per run); off218, Dummy64 and original sync218 passed. All successful
runs passed Cell, population, transfer, resume, guard, per-Cell final-state and
energy checks. Memcheck of LeanMD (627661 short, 627662 218 steps) reported no
non-suppressed errors but never exercised the path under Valgrind timing.

Limits. The patch leaks the source copy of each migrated buffered message
(reproducer leak check 627664: >=45/64 definitely lost); continuation-held
message closures are unresolved in general; the empty-recipient
LBCommData::compute_key read remains (suppressed narrowly in Memcheck runs).
Not an upstream-quality fix. Engineering diagnostics only: no performance
samples, traces, holdouts or Grid'5000 jobs. Benchmark/dependency submodules
unchanged. Artifacts: /data/ccgrid2027-grid5000/diagnostics/kabre/
20261018-kabre{08..12}; details in ccgrid2027/experiments/leanmd-multicast-debug/
RESULTS.md. No active jobs; Kabré usage 88.04 GiB.
