#!/bin/bash
# Runs tests/ingame.sh on Linux: builds and starts the mod under Xvfb into WORLD with a control socket, runs the phase,
# quits. Run from the mod folder:   MM_TOOL=<cargo-sunrise-mod> MM_RESOURCES=<prepared 26.3 dir> bash tests/vm-test.sh <world> <all|reload|idle>
cd "$(dirname "$0")/.." || exit 2
world=${1:?world}; phase=${2:-all}
export SUNRISE_NO_AUDIO=1 SUNRISE_LAUNCHER_NO_SELF_UPDATE=1
tool=${MM_TOOL:?cargo-sunrise-mod}; resources=${MM_RESOURCES:?prepared 26.3 resources}
run=$PWD/target/vm-runs/$world; mkdir -p "$run/game"
sock=/tmp/mm-$$.sock
export SUNRISE_CONTROL=$sock MM_SOCKET=$sock MM_GAME=$run/game
python() { python3 "$@"; }; export -f python
chmod +x tests/vm-ctl.py
timeout -k 10s 900s xvfb-run -a -s "-screen 0 1280x720x24" "$tool" sunrise-mod run --resources "$resources" -- --game-dir "$run/game" --offscreen --world "$world" --creative --control-socket "$sock" > "$run/game.log" 2>&1 &
game=$!
for _ in $(seq 1 120); do [ -S "$sock" ] && break; sleep 3; done
bash tests/ingame.sh "$PWD/tests/vm-ctl.py" "$phase" 2>&1 | tee "$run/$phase.log"
python3 tests/vm-ctl.py quit >/dev/null
wait "$game"
echo "pass $(grep -c '^PASS' "$run/$phase.log") fail $(grep -c '^FAIL' "$run/$phase.log") panics $(grep -c panicked "$run/game.log")"
