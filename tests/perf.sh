#!/bin/bash
# Performance A/B on a running game (after ingame.sh saved the showcase): bench and server capture with the 51
# showcase markings in view, then with them removed, alternated twice, same spot, 60 fps cap.
#   MM_SOCKET=<socket> MM_GAME=<game dir> bash tests/perf.sh <sunrise-ctl> <out file>
export MSYS_NO_PATHCONV=1
CTL=${1:?ctl}; OUT=${2:?out}
export SUNRISE_CONTROL="${MM_SOCKET:?control socket of the running game}"
c() { "$CTL" --timeout 60 "$@"; }
M=modernmarkings
c wait-ready > /dev/null
c command "gamerule advance_time false" > /dev/null; c command "time set noon" > /dev/null
c command "difficulty peaceful" > /dev/null; c command "gamemode spectator" > /dev/null
c options-set maxFps 60 > /dev/null
c command "tp @s 6.5 104 13.5 180 35" > /dev/null; c wait 60 > /dev/null
summ() { python -c "
import sys,json;d=json.load(sys.stdin);p=d.get('phases_avg_ms',{})
print('cpu_avg %.3f p50 %.3f p99 %.3f max %.3f | gpu %.3f | tick %.4f render %.3f prepare %.3f | frames %d' % (d['cpu']['avg_ms'],d['cpu']['p50_ms'],d['cpu']['p99_ms'],d['max_ms'],(d.get('gpu') or {}).get('avg_ms',0),p.get('tick',0),p.get('render',0),p.get('prepare',0),d['frames']))"; }
cap() { local r; r=$(c profile start --seconds 10 2>&1 | head -c 200); c wait 240 > /dev/null; echo "$r | $(ls -t "${MM_GAME:?}/reports/"*.hzperf 2>/dev/null | head -1)"; }
save_states() { c blocks 0 100 0 12 102 12 | python -c "import sys,json;d=json.load(sys.stdin);print(sum(v for k,v in d.get('counts',{}).items() if '$M' in k))"; }
: > "$OUT"
for round in $(seq 1 ${ROUNDS:-3}); do
  echo "round $round markings in place: $(save_states)" | tee -a "$OUT"
  echo "  with:    $(c bench 12 | summ)" | tee -a "$OUT"
  echo "  capture with: $(cap)" | tee -a "$OUT"
  # Remove the markings (and only them), bench the same view, then put them back from states.txt.
  c command "fill 0 100 1 12 102 12 minecraft:air replace #$M:floor_markings" > /dev/null
  c command "fill 0 100 1 12 102 12 minecraft:air replace #$M:wall_markings" > /dev/null
  c wait 40 > /dev/null
  echo "  without (left: $(save_states)): $(c bench 12 | summ)" | tee -a "$OUT"
  echo "  capture without: $(cap)" | tee -a "$OUT"
  G=${MM_GAME:?}
  while IFS='=' read -r p s; do c setblock ${p//,/ } "$s" > /dev/null; done < "$G/shots/states.txt"
  c wait 40 > /dev/null
done
c options-set maxFps 260 > /dev/null
