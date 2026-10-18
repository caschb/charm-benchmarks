#!/bin/bash
# Extract the tarred Chapter 7 traces to /data/rerun-ch7/traces/<label>.
set -eu
T=/data/rerun-ch7/traces
CB=/data/ccgrid/changa_bench
LB=/data/ccgrid/leanmd_bench/000000
x() { mkdir -p "$T/$1"; tar -xzf "$2" -C "$T/$1"; echo "$1 $(ls "$T/$1" | wc -l) files"; }
x changa-default0-605954 $CB/000000/000000_run-program/work/trace_605954_1_20.tar.gz
x changa-ppn0-605957     $CB/000001/000000_run-program/work/trace_605957_1_1.tar.gz
x changa-ppn1-605958     $CB/000001/000001_run-program/work/trace_605958_2_2.tar.gz
x changa-ppn2-605959     $CB/000001/000002_run-program/work/trace_605959_4_4.tar.gz
x leanmd-sweep1-605951   $LB/000000_run-program/work/trace_605951_1_20.tar.gz
x leanmd-sweep2-605952   $LB/000001_run-program/work/trace_605952_2_40.tar.gz
x leanmd-sweep4-605953   $LB/000002_run-program/work/trace_605953_4_80.tar.gz
ln -sfn /home/casch/Projects/thesis_stuff/traces/changa_smoke_598495 $T/changa-smoke-598495
ln -sfn /home/casch/Projects/thesis_stuff/traces/kabre_1_80_GreedyLB_198101 $T/leanmd80-198101
ln -sfn /data/thesis/leanmd-validate/1host $T/leanmd-val-600520
