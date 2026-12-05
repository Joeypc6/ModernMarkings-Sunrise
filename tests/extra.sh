#!/bin/bash
# Second in-game run: map colour, the four wall facings and their outline, chalk, creative inventory, recipe viewer.
#   MM_SOCKET=<socket> MM_GAME=<game dir> bash tests/extra.sh <sunrise-ctl>
export MSYS_NO_PATHCONV=1
CTL=${1:?ctl}
export SUNRISE_CONTROL="${MM_SOCKET:?}"
c() { "$CTL" --timeout 60 "$@"; }
OUT=${MM_GAME:?game directory}/shots; mkdir -p "$OUT"
shot() { c screenshot "$(cygpath -w "$OUT" 2>/dev/null || echo "$OUT")/$1.png" >/dev/null; echo "shot $1"; }
has() { if echo "$2" | grep -q -- "$3"; then echo "PASS $1"; else echo "FAIL $1: $(echo "$2" | head -c 300)"; fi; }
M=modernmarkings
c wait-ready >/dev/null
for r in "gamerule advance_time false" "time set noon" "difficulty peaceful" "gamerule spawn_mobs false" "gamerule advance_weather false" "weather clear" "gamemode creative"; do c command "$r" >/dev/null; done
c command "effect give @s minecraft:instant_health 1 10" >/dev/null

echo "== wall facings and targeting outline"
c command "tp @s 8 105 40 0 0" >/dev/null; c wait 40 >/dev/null
c fill 0 99 32 16 99 48 minecraft:smooth_stone >/dev/null
c fill 0 100 32 16 104 48 minecraft:air >/dev/null
c fill 8 100 40 8 102 40 minecraft:light_gray_concrete >/dev/null
c setblock 8 101 39 "$M:wall_marking_letter_f[facing=north]" >/dev/null
c setblock 8 101 41 "$M:wall_marking_letter_f[facing=south]" >/dev/null
c setblock 7 101 40 "$M:wall_marking_letter_f[facing=west]" >/dev/null
c setblock 9 101 40 "$M:wall_marking_letter_f[facing=east]" >/dev/null
for v in "north 8.5 100 36.5 0" "south 8.5 100 44.5 180" "west 4.5 100 40.5 -90" "east 12.5 100 40.5 90"; do
  read d x y z yaw <<<"$v"
  c command "tp @s $x $y $z $yaw 0" >/dev/null; c wait 20 >/dev/null
  shot x2_wall_$d
  has "looking at the $d marking targets it" "$(c looking-at)" "wall_marking_letter_f\[facing=$d\]"
done
c setblock 3 99 34 minecraft:smooth_stone >/dev/null
c setblock 3 100 34 "$M:floor_marking_white_square[facing=north]" >/dev/null
c command "tp @s 3.5 100 36.5 180 38" >/dev/null; c wait 20 >/dev/null; shot x3_floor_outline

echo "== map colour: floor markings, wall markings, cobweb (colour WOOL, the original's cloth grey), white wool (white)"
c command "tp @s 0 202 0 0 90" >/dev/null; c wait 60 >/dev/null
for z in -40 -8 24; do c fill -48 199 $z 47 199 $((z + 31)) minecraft:stone >/dev/null; done
c fill -40 200 -30 -21 200 -11 "$M:floor_marking_white_square[facing=north]" >/dev/null
# Wall markings need a wall: rows of stone with a row of markings south of each (4 rows of marking per stone row).
for z in -30 -25 -20 -15; do
  c fill -10 200 $z 9 200 $z minecraft:stone >/dev/null
  c fill -10 200 $((z + 1)) 9 200 $((z + 1)) "$M:wall_marking_exit[facing=south]" >/dev/null
done
c wait 10 >/dev/null
has "wall markings stand in their rows" "$(c blocks -10 200 -29 9 200 -29 | grep -o '"modernmarkings:wall_marking_exit":[0-9]*')" ':20'
c fill 20 200 -30 39 200 -11 minecraft:cobweb >/dev/null
c fill 20 200 8 39 200 27 minecraft:white_wool >/dev/null
c command "tp @s 0 200 0 0 90" >/dev/null; c wait 20 >/dev/null
c command "clear @s" >/dev/null
c command "item replace entity @s weapon.mainhand with minecraft:map" >/dev/null; c wait 10 >/dev/null
c use-item >/dev/null; c wait 20 >/dev/null
c select minecraft:filled_map >/dev/null; c wait 400 >/dev/null
c command "tp @s 0 200 0 0 70" >/dev/null; c wait 100 >/dev/null
shot x1_map
c command "clear @s" >/dev/null

echo "== chalk stacks to 64, has no use and no recipe use"
c command "clear @s" >/dev/null; c command "give @s $M:chalk 70" >/dev/null; c wait 10 >/dev/null
inv=$(c inventory); echo "   $(echo "$inv" | python -c "import sys,json;d=json.load(sys.stdin);print([(h['item'],h.get('count')) for h in d['hotbar'] if h['item']])")"
has "a full stack of 64 and the other 6" "$(echo "$inv" | python -c "import sys,json;d=json.load(sys.stdin);print(sorted(h['count'] for h in d['hotbar'] if h['item']))")" "\[6, 64\]"
c command "tp @s 3.5 100 36.5 180 38" >/dev/null; c use-item >/dev/null; c wait 10 >/dev/null
has "using chalk places nothing and keeps the stack" "$(c inventory | python -c "import sys,json;print(json.load(sys.stdin)['counts'])")" "'$M:chalk': 70"
shot x4_chalk

echo "== creative inventory and the recipe viewer"
c command "clear @s" >/dev/null
c command "tp @s 3.5 100 36.5 180 0" >/dev/null
c open-inventory >/dev/null; c wait 20 >/dev/null
c click-button ">" >/dev/null; c wait 20 >/dev/null; shot x5_creative
c ui | python -c "import sys,json;print([(w.get('id'),w.get('label'),w['bounds'][:2]) for w in json.load(sys.stdin)['widgets'] if not w.get('id','').startswith('slot-')])"
# The first tab of page 2 (top row, left).
c click-at 145 62 >/dev/null; c wait 20 >/dev/null; shot x5_creative_tab
c ui | python -c "import sys,json;w=[w for w in json.load(sys.stdin)['widgets'] if w.get('stack')];print('tab items',[x['stack']['item'] for x in w][:12])"
c close >/dev/null
c command "gamemode survival" >/dev/null
c command "item replace entity @s hotbar.0 with $M:floor_marking_exit 4" >/dev/null
c open-inventory >/dev/null; c wait 20 >/dev/null
read x y <<<"$(c ui | python -c "import json,sys; w=[w for w in json.load(sys.stdin)['widgets'] if w['id']=='slot-0'][0]['bounds']; print(int(w[0]+8), int(w[1]+8))")"
c scroll-at $x $y 0 >/dev/null; c wait 5 >/dev/null; shot x6_jei_inventory
c key r tap >/dev/null; c wait 20 >/dev/null; shot x7_jei_recipe
c screen | head -c 400; echo
c close >/dev/null; c close >/dev/null
