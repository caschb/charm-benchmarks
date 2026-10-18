#!/bin/bash
# Projections reference reading of every Chapter 7 trace.
set -eu
P=/data/rerun-ch7/build/projections
J=/home/casch/Projects/thesis_stuff/projections/bin/projections.jar
D=/home/casch/Projects/thesis_stuff/master-thesis/thesis/data/projref
T=/data/rerun-ch7/traces
export DISPLAY=:0
for l in changa-smoke-598495 leanmd80-198101 changa-ppn0-605957 leanmd-val-600520 leanmd-sweep1-605951 leanmd-sweep2-605952 leanmd-sweep4-605953 changa-ppn1-605958 changa-ppn2-605959 changa-default0-605954; do
  sts=$(ls "$T/$l"/*.sts)
  echo "$(date -Is) $l"
  (builtin cd /tmp && java -cp $P/classes:$J:$P/driver -Xmx10G -Djava.awt.headless=false ProjValidate "$sts" > "$D/$l.tsv" 2> "/data/rerun-ch7/logs/projref-$l.err")
done
# The 80-PE LeanMD trace as archived in 2025, with its original VERSION 10.0 STS.
echo "$(date -Is) leanmd80-198101-original-sts"
(builtin cd /tmp && java -cp $P/classes:$J:$P/driver -Xmx10G -Djava.awt.headless=false ProjValidate /tmp/chk198101/kabre_1_80_GreedyLB_198101/leanmd.prj.sts > /data/rerun-ch7/logs/projref-leanmd80-198101-v10.tsv 2> /data/rerun-ch7/logs/projref-leanmd80-v10.err)
echo ALL_DONE
