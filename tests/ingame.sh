#!/bin/bash
# Modern Markings in-game test, on a running game with a control socket (see tests/README.md).
#   MM_SOCKET=<socket> MM_GAME=<game dir> bash tests/ingame.sh <sunrise-ctl> [all|reload|idle]
# Prints PASS/FAIL per check; screenshots go to $G/shots.
# ctl notes: `interact` turns the player and clicks in the same tick, so the server still has the old yaw: turn with
# `tp ... yaw pitch` and let a tick pass first. `block` read right after a `setblock` can still show the old state: re-read.
export MSYS_NO_PATHCONV=1
CTL=${1:?sunrise-ctl.exe}
PHASE=${2:-all}
export SUNRISE_CONTROL="${MM_SOCKET:?control socket of the running game}"
c() { "$CTL" --timeout 30 "$@"; }
G=${MM_GAME:?game directory, screenshots go to $G/shots}
OUT=$G/shots
mkdir -p "$OUT"
HERE=$(cd "$(dirname "$0")/.." && pwd)
shot() { c screenshot "$(cygpath -w "$OUT" 2>/dev/null || echo "$OUT")/$1.png" >/dev/null; echo "shot $1"; }
step() { echo "== $*"; }
has() { if echo "$2" | grep -q -- "$3"; then echo "PASS $1"; else echo "FAIL $1: $(echo "$2" | head -c 400)"; fi; }
hasnt() { if echo "$2" | grep -q -- "$3"; then echo "FAIL $1: $(echo "$2" | head -c 400)"; else echo "PASS $1"; fi; }
# The state at a position, re-read until it shows WANT (up to ~1 s).
state() { local s; for _ in 1 2 3 4 5; do s=$(c block "$1" "$2" "$3" | grep -o '"state":"[^"]*"'); echo "$s" | grep -qF -- "${4:-\"}" && break; c wait 4 > /dev/null; done; echo "$s"; }
hand() { c command "item replace entity @s weapon.mainhand with $1 ${2:-64}" > /dev/null; }
tpl() { c command "tp @s $1 $2 $3 $4 $5" > /dev/null; c wait 3 > /dev/null; }   # x y z yaw pitch
pos() { c state | python -c "import sys,json;p=json.load(sys.stdin)['player'];print(*p['position'])"; }
M=modernmarkings

c wait-ready > /dev/null
c command "gamerule advance_time false" > /dev/null
c command "time set noon" > /dev/null
c command "difficulty peaceful" > /dev/null

if [ "$PHASE" = idle ]; then echo idle; exit 0; fi

if [ "$PHASE" = reload ]; then
  step "R after save and reload: every placed marking keeps its state"
  n=0; bad=0
  while IFS='=' read -r p want; do
    [ -z "$p" ] && continue
    got=$(state ${p//,/ } "$want")
    n=$((n + 1))
    echo "$got" | grep -qF -- "\"$want\"" || { bad=$((bad + 1)); echo "   differs $p: want $want got $got"; }
  done < "$OUT/states.txt"
  has "all $n saved markings identical after reload" "differs=$bad" "differs=0"
  tpl 6.5 104 13.5 180 35; c wait 10 > /dev/null; shot r1_after_reload
  exit 0
fi

# A clean test area: a stone floor at y 99, air above.
c command "gamemode creative" > /dev/null
tpl 8 104 8 0 0; c wait-ready > /dev/null
# The world spawns far away: the test area's chunks load after the teleport, and a fill there changes nothing
# until they do. Retry until the floor is really there.
for _ in $(seq 1 30); do
  c fill -4 99 -4 24 99 30 minecraft:stone > /dev/null
  [ "$(c block 24 99 30 | grep -o '"state":"[^"]*"')" = '"state":"minecraft:stone"' ] && [ "$(c block -4 99 -4 | grep -o '"state":"[^"]*"')" = '"state":"minecraft:stone"' ] && break
  c wait 20 > /dev/null
done
has "test area built" "$(c block 10 99 10)" "minecraft:stone"
c fill -4 100 -4 24 112 30 minecraft:air > /dev/null
c command "kill @e[type=item]" > /dev/null

step "1 every marking registers and places (floors on stone, walls against stone)"
c fill -2 110 -2 22 110 4 minecraft:stone > /dev/null     # the floor markings stand at y 111 on it
c fill -2 111 10 22 111 24 minecraft:stone > /dev/null    # wall rows; markings at odd z face north
for z in 9 11 13 15 17; do c fill -2 111 $z 22 111 $z minecraft:air > /dev/null; done
ids=$(grep -o "\"$M:[a-z0-9_]*\"" "$HERE/src/blocks.rs" | tr -d '"')
# Positions: floors in rows of 20 at z 0..4, walls in rows of 20 at z 9,11,13,.. (against the stone row behind).
declare -A at
i=0; j=0
for id in $ids; do
  case $id in
    *:floor_*) at[$id]="$((i % 20)) 111 $((i / 20))"; i=$((i + 1)) ;;
    *) at[$id]="$((j % 20)) 111 $((9 + 2 * (j / 20)))"; j=$((j + 1)) ;;
  esac
done
n=0
for id in $ids; do c setblock ${at[$id]} "$id[facing=north]" > /dev/null; n=$((n + 1)); done
c wait 10 > /dev/null
bad=0
for id in $ids; do
  s=$(c block ${at[$id]} | grep -o '"state":"[^"]*"')
  echo "$s" | grep -qF "\"$id[facing=north" || { bad=$((bad + 1)); echo "   missing $id at ${at[$id]}: $s"; }
done
has "all $n markings place and stay (0 missing)" "missing=$bad" "missing=0"
tpl 9.5 118 -4.5 0 55; c wait 10 > /dev/null; shot 01_all_floor
tpl 9.5 112 1.5 0 10; c wait 10 > /dev/null; shot 01_all_wall
c fill -2 110 -2 22 112 24 minecraft:air > /dev/null

step "2 floor markings face the way the placer looks"
hand $M:floor_marking_yellow_arrow
for dir in north south east west; do
  case $dir in
    north) tx=4; tz=4; px=4.5; pz=7.5; yaw=180 ;;
    south) tx=4; tz=8; px=4.5; pz=5.5; yaw=0 ;;
    east)  tx=8; tz=12; px=5.5; pz=12.5; yaw=-90 ;;
    west)  tx=4; tz=12; px=7.5; pz=12.5; yaw=90 ;;
  esac
  tpl $px 100 $pz $yaw 60
  c interact $tx 99 $tz up > /dev/null
  has "floor arrow placed facing $dir" "$(state $tx 100 $tz "facing=$dir")" "$M:floor_marking_yellow_arrow\[facing=$dir\]"
done
tpl 6 103 15.5 180 45; shot 02_floor_arrows

step "3 a floor marking needs a solid top below"
c setblock 12 100 4 minecraft:oak_fence > /dev/null
c setblock 12 100 6 minecraft:stone_slab > /dev/null
c setblock 12 100 8 minecraft:glass > /dev/null
tpl 12.5 101 10.5 180 45
c interact 12 100 6 up > /dev/null
has "not on a bottom slab" "$(state 12 101 6)" "minecraft:air"
tpl 12.5 101 1.5 0 45
c interact 12 100 4 up > /dev/null
has "not on a fence" "$(state 12 101 4)" "minecraft:air"
tpl 12.5 101 11.5 180 45
c interact 12 100 8 up > /dev/null
has "not on glass (1.7.10 isSideSolid)" "$(state 12 101 8)" "minecraft:air"
i=0
for sup in "glowstone no" "ice no" "oak_leaves no" "redstone_block no" "stone_slab[type=top] yes" "oak_stairs[half=top] yes" "oak_planks yes" "hopper yes"; do
  read blk want <<<"$sup"; x=$((14 + i % 4 * 2)); z=$((20 + i / 4 * 3)); i=$((i + 1))
  c setblock $x 100 $z "minecraft:$blk" > /dev/null
  tpl $x.5 101 $((z + 2)).5 180 45
  sneak=; [ "$blk" = hopper ] && sneak=--sneak
  c interact $x 100 $z up $sneak > /dev/null
  if [ "$want" = yes ]; then has "on $blk" "$(state $x 101 $z $M)" "$M:floor_marking_yellow_arrow"
  else has "not on $blk" "$(state $x 101 $z)" "minecraft:air"; fi
done
c fill 14 100 20 22 101 23 minecraft:air > /dev/null
c setblock 12 100 8 minecraft:stone > /dev/null
tpl 12.5 101 11.5 180 45
c interact 12 100 8 up > /dev/null
has "on stone" "$(state 12 101 8 $M)" "$M:floor_marking_yellow_arrow"

step "4 a floor marking drops when its support goes"
c command "kill @e[type=item]" > /dev/null
c setblock 12 100 8 minecraft:air > /dev/null
c wait 4 > /dev/null
has "marking gone" "$(state 12 101 8 air)" "minecraft:air"
has "marking dropped as an item" "$(c entities 16)" "floor_marking_yellow_arrow"
c command "kill @e[type=item]" > /dev/null

step "5 wall markings go on the clicked side of a wall, facing out"
c fill 16 100 4 16 102 12 minecraft:stone_bricks > /dev/null
hand $M:wall_marking_warning_danger
tpl 18.5 100 6.5 90 0
c interact 16 101 6 east > /dev/null
has "on the east face, facing east" "$(state 17 101 6 $M)" "$M:wall_marking_warning_danger\[facing=east"
tpl 14.5 100 6.5 -90 0
c interact 16 101 6 west > /dev/null
has "on the west face, facing west" "$(state 15 101 6 $M)" "$M:wall_marking_warning_danger\[facing=west"
# Clicking the floor while looking at a wall: MarkingWall faces it along the look direction (the marking sits on the
# edge nearest the placer) and it drops at the first neighbour update with nothing behind it.
tpl 13.5 100 9.5 -90 50
c interact 15 99 9 up > /dev/null
has "floor click with a wall ahead: faces along the look direction" "$(state 15 100 9 $M)" "$M:wall_marking_warning_danger\[facing=east"
c setblock 15 101 9 minecraft:stone > /dev/null; c wait 4 > /dev/null
has "and drops at the next update with nothing behind" "$(state 15 100 9 air)" "minecraft:air"
c setblock 15 101 9 minecraft:air > /dev/null
tpl 13.5 100 20.5 -90 50
c interact 15 99 20 up > /dev/null
has "floor click with no wall ahead: nothing placed" "$(state 15 100 20)" "minecraft:air"
c setblock 20 101 18 minecraft:glass > /dev/null
tpl 18.5 100 18.5 -90 0
c interact 20 101 18 west > /dev/null
has "not on a glass wall" "$(state 19 101 18)" "minecraft:air"
c setblock 20 101 18 minecraft:air > /dev/null
c setblock 15 100 9 "$M:wall_marking_warning_danger[facing=west]" > /dev/null
tpl 12.5 101 7.5 -90 10; shot 05_wall_markings

step "6 a wall marking drops when its wall goes"
c command "kill @e[type=item]" > /dev/null
c setblock 16 101 6 minecraft:air > /dev/null
c wait 4 > /dev/null
has "both wall markings gone" "$(state 17 101 6 air) $(state 15 101 6 air)" '"state":"minecraft:air".*"state":"minecraft:air"'
has "dropped as items" "$(c entities 16)" "wall_marking_warning_danger"
c command "kill @e[type=item]" > /dev/null

step "7 no collision: walk through a wall marking, stand on the stone under a floor marking"
c fill 0 100 16 0 106 16 minecraft:stone_bricks > /dev/null
for y in 100 101 102 103; do c setblock 1 $y 16 "$M:wall_marking_exit[facing=east]" > /dev/null; done
c setblock 4 100 4 "$M:floor_marking_yellow_arrow[facing=north]" > /dev/null
c command "gamemode survival" > /dev/null
tpl 3.5 100 16.5 90 0
c move forward 1.5 > /dev/null; c wait 20 > /dev/null
read px py pz < <(pos)
echo "   after walking at the wall: $px $py $pz"
has "walked into the marking's cell (x < 2)" "$(python -c "print('in' if $px < 2.0 else 'out')")" "^in"
has "did not climb (y stays 100)" "$(python -c "print('ground' if abs($py - 100) < 0.01 else 'up')")" "^ground"
tpl 4.5 100 4.5 0 0; c wait 10 > /dev/null
read px py pz < <(pos)
has "standing on a floor marking at the stone's height (y $py)" "$(python -c "print('ground' if abs($py - 100) < 0.001 else 'raised')")" "^ground"

step "8 markings break instantly and drop themselves (survival)"
c command "clear @s" > /dev/null
tpl 4.5 100 6.5 180 60
r=$(c break 4 100 4)
echo "   $(echo "$r" | head -c 300)"
has "the marking breaks" "$(state 4 100 4 air)" "minecraft:air"
has "it drops itself" "$r" "floor_marking_yellow_arrow"
# Control: a vanilla block of hardness 0 (a torch) broken the same way, in the same game.
c setblock 4 100 4 minecraft:torch > /dev/null; c wait 10 > /dev/null
t=$(c break 4 100 4)
mt=$(echo "$r" | grep -o '"ticks":[0-9]*' | cut -d: -f2); tt=$(echo "$t" | grep -o '"ticks":[0-9]*' | cut -d: -f2)
echo "   break ticks: marking $mt, torch $tt"
has "as fast as a hardness-0 vanilla block (marking $mt, torch $tt ticks)" "$(python -c "print('ok' if $mt <= $tt + 2 else 'slow')")" "^ok"
c command "gamemode creative" > /dev/null

step "9 recipes: paper on any planks (birch here) makes 64 floor markings, paper beside it 64 wall markings"
grid() { c menu | python -c "import sys,json;d=json.load(sys.stdin);print({s['slot']:(s['stack']['item'],s['stack']['count']) for s in d.get('slots',[]) if s.get('stack')})"; }
c command "clear @s" > /dev/null
c command "gamemode survival" > /dev/null
c command "item replace entity @s hotbar.0 with minecraft:paper 2" > /dev/null
c command "item replace entity @s hotbar.1 with minecraft:birch_planks 2" > /dev/null
c open-inventory > /dev/null; c wait 10 > /dev/null
c click-slot 0 > /dev/null; c click-slot 100 right > /dev/null; c click-slot 0 > /dev/null
c click-slot 1 > /dev/null; c click-slot 102 right > /dev/null; c click-slot 1 > /dev/null
c wait 10 > /dev/null
g=$(grid); echo "   $g"
has "floor recipe result" "$g" "200: ('$M:floor_marking_exit', 64)"
shot 09_floor_recipe
c click-slot 102 > /dev/null; c click-slot 1 > /dev/null
c click-slot 1 > /dev/null; c click-slot 101 right > /dev/null; c click-slot 1 > /dev/null
c wait 10 > /dev/null
g=$(grid); echo "   $g"
has "wall recipe result" "$g" "200: ('$M:wall_marking_exit', 64)"
c click-slot 200 shift > /dev/null; c sleep 0.5 > /dev/null
has "crafted 64 wall markings" "$(c inventory | python -c "import sys,json;print(json.load(sys.stdin)['counts'])")" "'$M:wall_marking_exit': 64"
c close > /dev/null
c command "gamemode creative" > /dev/null

step "10 the stonecutter turns a marking into any other of its kind"
c command "clear @s" > /dev/null
c command "item replace entity @s hotbar.0 with $M:floor_marking_exit 4" > /dev/null
c command "item replace entity @s hotbar.1 with $M:wall_marking_exit 4" > /dev/null
c setblock 8 100 18 minecraft:stonecutter > /dev/null
tpl 8.5 100 20.5 180 30
cut() { c menu | python -c "
import sys,json;i=json.load(sys.stdin)['info'];r=[x if isinstance(x,str) else x.get('item') for x in i['recipe_results']]
print(len(r),'floor',sum('floor_' in str(x) for x in r),'wall',sum('wall_' in str(x) for x in r))"; }
c interact 8 100 18 > /dev/null; c sleep 0.5 > /dev/null
c click-slot 0 > /dev/null; c click-slot 600 > /dev/null; c wait 3 > /dev/null
has "a floor marking: the 87 floor markings, no wall markings" "$(cut)" "^87 floor 87 wall 0"
shot 10_stonecutter
c click-slot 600 > /dev/null; c click-slot 0 > /dev/null
c click-slot 1 > /dev/null; c click-slot 600 > /dev/null; c wait 3 > /dev/null
has "a wall marking: the 83 wall markings, no floor markings" "$(cut)" "^83 floor 0 wall 83"
c click-slot 600 > /dev/null; c click-slot 1 > /dev/null
c close > /dev/null

step "11 markings burn as furnace fuel (4 ticks)"
c setblock 4 100 18 minecraft:furnace > /dev/null
c command "item replace block 4 100 18 container.0 with minecraft:raw_iron 1" > /dev/null
c command "item replace block 4 100 18 container.1 with $M:floor_marking_exit 3" > /dev/null
c wait 2 > /dev/null
has "furnace lit by a marking" "$(state 4 100 18 lit=true)" "lit=true"
c wait 20 > /dev/null
hasnt "3 markings used up within 22 ticks (4 ticks each)" "$(c container 4 100 18)" "floor_marking_exit"

step "12 running water washes a floor marking away, and it drops"
c command "kill @e[type=item]" > /dev/null
c fill 18 100 24 22 100 26 minecraft:stone > /dev/null
c fill 19 100 25 21 100 25 minecraft:air > /dev/null
c setblock 20 100 25 "$M:floor_marking_redx[facing=north]" > /dev/null
c setblock 19 100 25 minecraft:water > /dev/null
c wait 30 > /dev/null
has "washed away" "$(state 20 100 25 water)" "water"
has "dropped as an item" "$(c entities 40)" "floor_marking_redx"
c fill 17 99 23 23 101 27 minecraft:stone > /dev/null
c command "kill @e[type=item]" > /dev/null

step "12b water and lava wash wall markings and floor markings away"
c fill 18 100 24 22 102 26 minecraft:stone > /dev/null
c fill 19 100 25 21 100 25 minecraft:air > /dev/null
c setblock 20 100 25 "$M:wall_marking_exit[facing=north]" > /dev/null
has "wall marking set" "$(state 20 100 25 $M)" "wall_marking_exit"
c setblock 19 100 25 minecraft:water > /dev/null; c wait 30 > /dev/null
has "water washes a wall marking away" "$(state 20 100 25 water)" "water"
for kind in wall_marking_exit floor_marking_redx; do
  c fill 19 100 25 21 100 25 minecraft:air > /dev/null
  c setblock 20 100 25 "$M:$kind[facing=north]" > /dev/null
  c setblock 19 100 25 minecraft:lava > /dev/null; c wait 90 > /dev/null
  has "lava removes a $kind" "$(state 20 100 25 lava)" "lava"
done
c fill 17 99 23 23 103 27 minecraft:stone > /dev/null
c command "kill @e[type=item]" > /dev/null

step "12c pistons push a marking"
c setblock 2 100 21 "minecraft:piston[facing=east]" > /dev/null
c setblock 3 100 21 "$M:floor_marking_yellow_arrow[facing=west]" > /dev/null
c setblock 2 101 21 minecraft:redstone_block > /dev/null; c wait 20 > /dev/null
has "pushed one cell, facing kept" "$(state 4 100 21 $M)" "floor_marking_yellow_arrow\[facing=west\]"
c fill 2 100 21 5 101 21 minecraft:air > /dev/null

step "12d an explosion removes a marking"
c setblock 4 100 26 "$M:floor_marking_exit[facing=north]" > /dev/null
c command "summon minecraft:tnt 5.5 100 26.5 {fuse:1}" > /dev/null; c wait 20 > /dev/null
has "destroyed by TNT" "$(state 4 100 26)" "minecraft:air"
c fill 0 99 23 10 99 29 minecraft:stone > /dev/null; c fill 0 100 23 10 102 29 minecraft:air > /dev/null
c command "kill @e[type=item]" > /dev/null

step "12e markings emit no light"
c fill -3 100 26 -1 102 28 minecraft:stone > /dev/null
c setblock -2 101 27 minecraft:air > /dev/null
c setblock -2 100 27 minecraft:stone > /dev/null
c setblock -2 101 27 "$M:floor_marking_yellow_arrow[facing=north]" > /dev/null; c wait 20 > /dev/null
l=$(c light -2 101 27 -2 101 27); echo "   $(echo "$l" | head -c 300)"
has "block light stays 0 in a closed cell" "$l" '"block[^}]*\b0\b'
c fill -3 100 26 -1 102 28 minecraft:air > /dev/null

step "12f lava nearby sets a marking on fire (stone control: no fire)"
c command "gamerule random_tick_speed 800" > /dev/null
c command "gamerule fire_spread_radius_around_player -1" > /dev/null
fires() { c blocks $1 100 $2 $(($1 + 6)) 104 $(($2 + 6)) | python -c "import sys,json;print(sum(v for k,v in json.load(sys.stdin)['counts'].items() if 'fire' in k))"; }
for case in "0 $M:floor_marking_exit" "12 minecraft:air"; do
  read x blk <<<"$case"
  c fill $x 99 24 $((x + 6)) 99 30 minecraft:stone > /dev/null
  c fill $((x + 1)) 100 25 $((x + 5)) 100 29 "$blk" > /dev/null
  c setblock $((x + 3)) 100 27 minecraft:lava > /dev/null
  seen=0; for _ in $(seq 1 30); do n=$(fires $x 24); [ "$n" -gt 0 ] && { seen=1; break; }; c wait 10 > /dev/null; done
  echo "   $blk: fire seen=$seen"
  if [ "$blk" = minecraft:air ]; then has "stone alone: no fire" "seen=$seen" "seen=0"; else has "markings beside lava: fire appears" "seen=$seen" "seen=1"; fi
  c fill $x 100 24 $((x + 6)) 104 30 minecraft:air > /dev/null
done
c command "gamerule random_tick_speed 3" > /dev/null
c command "kill @e[type=item]" > /dev/null

step "13 tooltips and the W guide"
c command "clear @s" > /dev/null
c command "item replace entity @s hotbar.0 with $M:floor_marking_yellow_arrow 1" > /dev/null
c command "item replace entity @s hotbar.1 with $M:wall_marking_voltage_hv 1" > /dev/null
c command "gamemode survival" > /dev/null
for k in 0 1; do
  c open-inventory > /dev/null; c sleep 0.5 > /dev/null
  read x y <<<"$(c ui | python -c "import json,sys; w=[w for w in json.load(sys.stdin)['widgets'] if w['id']=='slot-$k'][0]['bounds']; print(int(w[0]+8), int(w[1]+8))")"
  c scroll-at $x $y 0 > /dev/null; c wait 3 > /dev/null
  shot 13_tooltip_$k
  c key w tap > /dev/null; c wait 10 > /dev/null
  shot 13_guide_$k
  c key escape tap > /dev/null; c wait 3 > /dev/null
  c close > /dev/null
done
c command "gamemode creative" > /dev/null

step "14 showcase and states for the reload check"
c command "kill @e[type=item]" > /dev/null
: > "$OUT/states.txt"
put() { c setblock $1 $2 $3 "$4" > /dev/null; echo "$1,$2,$3=$4" >> "$OUT/states.txt"; }
c fill 0 100 0 12 106 13 minecraft:air > /dev/null
c fill 0 99 0 12 99 12 minecraft:smooth_stone > /dev/null
c fill 0 100 0 12 102 0 minecraft:light_gray_concrete > /dev/null
for z in 2 3 4 5 6 7 8 9 10 11; do put 6 100 $z "$M:floor_marking_yellow_singleline[facing=north]"; done
put 6 100 1 "$M:floor_marking_yellow_t_crossing[facing=south]"
for x in 2 3 4 5; do put $x 100 1 "$M:floor_marking_yellow_singleline[facing=east]"; done
for x in 7 8 9 10; do put $x 100 1 "$M:floor_marking_yellow_arrow[facing=east]"; done
for z in 3 5 7 9 11; do put 3 100 $z "$M:floor_marking_white_lane[facing=north]"; put 9 100 $z "$M:floor_marking_whiteblack_hazardline[facing=north]"; done
put 1 100 6 "$M:floor_marking_noentry[facing=north]"
put 11 100 6 "$M:floor_marking_danger_yellow[facing=north]"
x=2; for l in m a r k s; do put $x 100 12 "$M:floor_marking_letter_$l[facing=north]"; x=$((x + 1)); done
x=1; for w in symbol_electric voltage_hv warning_danger first_aid fire_extinguisher exit symbol_radiation voltage_luv symbol_chemical arrowright hazard_diamond; do
  put $x 102 1 "$M:wall_marking_$w[facing=south]"; x=$((x + 1)); done
x=4; for d in number_1 number_2 number_dash letter_a; do put $x 101 1 "$M:wall_marking_$d[facing=south]"; x=$((x + 1)); done
bad=0; while IFS='=' read -r p want; do s=$(state ${p//,/ } "$want"); echo "$s" | grep -qF -- "\"$want\"" || { bad=$((bad + 1)); echo "   $p want $want got $s"; }; done < "$OUT/states.txt"
has "showcase: $(wc -l < "$OUT/states.txt") markings placed as set" "bad=$bad" "bad=0"
c command "clear @s" > /dev/null; c key f1 tap > /dev/null
tpl 6.5 104 13.5 180 35; c wait 10 > /dev/null; shot 14_showcase
tpl 6.5 101 6.5 180 10; c wait 5 > /dev/null; shot 14_wall_close
tpl 6.5 102 8.5 180 80; c wait 5 > /dev/null; shot 14_floor_close
tpl 13.5 104 -2.5 135 30; c wait 5 > /dev/null; shot 14_angle
c key f1 tap > /dev/null

step "15 performance: frames with markings in view"
tpl 6.5 104 13.5 180 35; c wait 20 > /dev/null
echo "   bench: $(c bench 8 | head -c 700)"
c save > /dev/null
echo "states saved: $(wc -l < "$OUT/states.txt")"
