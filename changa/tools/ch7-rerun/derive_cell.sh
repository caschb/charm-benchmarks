#!/bin/bash
# Rebuild the phase2 derived tables of one cell from the pinned conversion.
#   derive_cell.sh <cell>   (ppn0 ppn1 ppn2 default0 leanmd1 leanmd2 leanmd4 leanmdval)
set -eu
c=$1
P=/data/rerun-ch7/phase2; D=$P/data/$c; L=/data/rerun-ch7/logs
CB=/data/ccgrid/changa_bench; LB=/data/ccgrid/leanmd_bench/000000
UV="uv run -q --with polars --with numpy --with scikit-learn python"
case $c in
  ppn0) phys=$CB/000001/000000_run-program/work/cube300.physics.csv; raw=/data/rerun-ch7/traces/changa-ppn0-605957 ;;
  ppn1) phys=$CB/000001/000001_run-program/work/cube300.physics.csv; raw=/data/rerun-ch7/traces/changa-ppn1-605958 ;;
  ppn2) phys=$CB/000001/000002_run-program/work/cube300.physics.csv; raw=/data/rerun-ch7/traces/changa-ppn2-605959 ;;
  default0) phys=$CB/000000/000000_run-program/work/cube300.physics.csv; raw=/data/rerun-ch7/traces/changa-default0-605954 ;;
  default1) phys=$CB/000000/000001_run-program/work/cube300.physics.csv; raw=/data/rerun-ch7/traces/changa-default1-605955 ;;
  default2) phys=$CB/000000/000002_run-program/work/cube300.physics.csv; raw=/data/rerun-ch7/traces/changa-default2-605956 ;;
  leanmd1) dom=$LB/000000_run-program/work/leanmd.domain.csv ;;
  leanmd2) dom=$LB/000001_run-program/work/leanmd.domain.csv ;;
  leanmd4) dom=$LB/000002_run-program/work/leanmd.domain.csv ;;
  leanmdval) dom=/data/thesis/leanmd-validate/domain_1host.csv ;;
esac
builtin cd $P
{
case $c in
  ppn*|default*)
    chk=/data/rerun-ch7/phasecheck/$c; rm -rf $chk; mkdir -p $chk
    ln -s "$raw"/ChaNGa.* "$phys" $chk/
    echo "== check_phase"; $UV check_phase.py $chk || true
    echo "== join"; $UV join_phase2.py $D/out "$phys" -o $D/joined.parquet
    [ -z "${JOIN_ONLY:-}" ] && { echo "== entry_method_cost"; $UV entry_method_cost.py $D/out -o $D/entry_method_cost.parquet; }
    if [ -z "${JOIN_ONLY:-}" ]; then echo "== comm_graph"; $UV comm_graph.py $D; fi ;;
  leanmd*)
    echo "== join_leanmd"; $UV join_leanmd.py $D/out "$dom" -o $D/joined_cell.parquet --compute-out $D/joined_compute.parquet
    echo "== anatomy"; $UV leanmd_anatomy.py $D/out "$dom" -o $D/anatomy.parquet ;;
esac
echo DONE
} > $L/derive-$c.log 2>&1
