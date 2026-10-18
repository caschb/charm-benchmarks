#!/bin/bash
set -eu
B=/data/rerun-ch7/build/charmvz-rel/charmvz
for l in changa-default1-605955 changa-default2-605956; do
  rm -rf /data/rerun-ch7/out/$l
  echo "$(date -Is) $l"
  $B -l /data/rerun-ch7/traces/$l/ -o /data/rerun-ch7/out/$l -s GravityPhase --memory-budget 8G --spill-dir /data/rerun-ch7/spill > /data/rerun-ch7/logs/convert-$l.log 2>&1
done
echo ALL_DONE
