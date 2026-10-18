#!/bin/bash
# Canonical conversions with the pinned workstation build (untimed).
set -eu
B=/data/rerun-ch7/build/charmvz-rel/charmvz
T=/data/rerun-ch7/traces; O=/data/rerun-ch7/out; L=/data/rerun-ch7/logs
for l in changa-smoke-598495 leanmd80-198101 changa-ppn0-605957 leanmd-val-600520 leanmd-sweep1-605951 leanmd-sweep2-605952 leanmd-sweep4-605953 changa-ppn1-605958 changa-ppn2-605959 changa-default0-605954; do
  case $l in changa-default0*|changa-ppn*) s="-s GravityPhase" ;; *) s="" ;; esac
  rm -rf "$O/$l"
  echo "$(date -Is) $l $s"
  "$B" -l "$T/$l/" -o "$O/$l" $s > "$L/convert-$l.log" 2>&1
  uv run -q --with pyarrow python -I /home/casch/Projects/thesis_stuff/rerun-ch7/tools/digest_tables.py "$O/$l" > "$L/digest-$l.txt"
done
echo ALL_DONE
