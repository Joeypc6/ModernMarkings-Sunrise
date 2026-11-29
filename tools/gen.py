"""Generates Modern Markings' assets and data from the GTNH original.

Reads the original's `ModBlocks.java` (the block list, in creative-tab order), its `en_US.lang` and its textures from
`deps/modernmarkings-src`, and writes every blockstate, model, item definition, block declaration, loot table, recipe,
tag, the creative tab and `en_us.json` under this mod folder. Run with `python -I tools/gen.py [<original src>]`.
"""

import json
import os
import re
import shutil
import sys

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "deps", "modernmarkings-src")
MAIN = os.path.join(SRC, "src", "main")
NS = "modernmarkings"
ASSETS = os.path.join(HERE, "assets", NS)
DATA = os.path.join(HERE, "data", NS)

# The marking's thickness in model pixels (the original drew 0.0005 of a block, 0.008 px, and selected 0.0001).
# 0.1 px stays flat to the eye and keeps clear of the surface below at any view distance (no z-fighting).
THICK = 0.1
# Targeting outline thickness in blocks: the original's ray-trace bounds for walls (setBlockBoundsBasedOnState, 0.01).
OUTLINE = 0.01


def write(path, value):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        if isinstance(value, str):
            f.write(value)
        else:
            json.dump(value, f, indent=2, ensure_ascii=False)
            f.write("\n")


def blocks():
    src = open(os.path.join(MAIN, "java", "modernmarkings", "init", "ModBlocks.java"), encoding="utf-8").read()
    found = re.findall(r'new (MarkingFloor|MarkingWall)\("([a-z0-9_]+)", "([a-z0-9_]+)"\)', src)
    return [("floor" if kind == "MarkingFloor" else "wall", name, tex) for kind, name, tex in found]


def lang():
    out = {}
    for line in open(os.path.join(MAIN, "resources", "assets", NS, "lang", "en_US.lang"), encoding="utf-8"):
        line = line.strip()
        if "=" in line and not line.startswith("#"):
            k, v = line.split("=", 1)
            out[k] = v
    return out


def main():
    bl = blocks()
    assert len(bl) == 170, len(bl)
    names = lang()
    for sub in ("blockstates", "models", "items", "textures", "lang"):
        shutil.rmtree(os.path.join(ASSETS, sub), ignore_errors=True)
    for sub in ("sunrise", "loot_table", "recipe", "tags"):
        shutil.rmtree(os.path.join(DATA, sub), ignore_errors=True)
    shutil.rmtree(os.path.join(HERE, "data", "minecraft"), ignore_errors=True)

    # Textures: the original's, only those a block or the chalk uses (ore_copper, ore_tin and the unregistered
    # white_double_arrow are leftovers of the example mod and never shown).
    tex_src = os.path.join(MAIN, "resources", "assets", NS, "textures")
    used = sorted({t for _, _, t in bl})
    for t in used:
        os.makedirs(os.path.join(ASSETS, "textures", "block"), exist_ok=True)
        shutil.copyfile(os.path.join(tex_src, "blocks", t + ".png"), os.path.join(ASSETS, "textures", "block", t + ".png"))
    os.makedirs(os.path.join(ASSETS, "textures", "item"), exist_ok=True)
    shutil.copyfile(os.path.join(tex_src, "items", "chalk.png"), os.path.join(ASSETS, "textures", "item", "chalk.png"))

    # Shared parent models: MarkingFloorRenderer / MarkingWallRenderer drew the texture on a thin box, both faces.
    write(os.path.join(ASSETS, "models", "block", "floor_marking.json"), {
        "parent": "minecraft:block/block",
        "render_type": "minecraft:cutout",
        "textures": {"particle": "#marking"},
        "elements": [{
            "from": [0, 0, 0], "to": [16, THICK, 16],
            "faces": {
                "up": {"uv": [0, 0, 16, 16], "texture": "#marking"},
                "down": {"uv": [0, 0, 16, 16], "texture": "#marking", "cullface": "down"},
            },
        }],
    })
    write(os.path.join(ASSETS, "models", "block", "wall_marking.json"), {
        "parent": "minecraft:block/block",
        "render_type": "minecraft:cutout",
        "textures": {"particle": "#marking"},
        "elements": [{
            "from": [0, 0, 16 - THICK], "to": [16, 16, 16],
            "faces": {
                "north": {"uv": [0, 0, 16, 16], "texture": "#marking"},
                "south": {"uv": [0, 0, 16, 16], "texture": "#marking", "cullface": "south"},
            },
        }],
    })

    # facing -> model y rotation. Floor: the texture's top points where the placer looked (MarkingFloor meta 0..3 with
    # uvRotateTop). Wall: the marking lies on the block behind it, its face toward `facing` (the ladder's layout).
    rot = {"north": 0, "east": 90, "south": 180, "west": 270}
    wall_shapes = {
        "north": [[0, 0, 1 - OUTLINE, 1, 1, 1]],
        "south": [[0, 0, 0, 1, 1, OUTLINE]],
        "west": [[1 - OUTLINE, 0, 0, 1, 1, 1]],
        "east": [[0, 0, 0, OUTLINE, 1, 1]],
    }
    # Every marking burns for 4 ticks (ModFuelHandler: a plank's 300 over the 64 markings it makes).
    fuel = {"minecraft:cooking_fuel": {"burn_time": 4, "speed_multiplier": 1.0}}
    en = {
        "itemGroup.modernmarkings.modernmarkings": names["itemGroup.modernmarkings.modernmarkings"],
        "item.modernmarkings.chalk": names["item.chalk.name"],
    }
    tab = ["modernmarkings:chalk"]
    tags = {"floor": [], "wall": []}
    for kind, name, tex in bl:
        bid = f"{NS}:{name}"
        tab.append(bid)
        tags[kind].append(bid)
        en[f"block.{NS}.{name}"] = names[f"tile.{name}.name"]
        write(os.path.join(ASSETS, "models", "block", name + ".json"), {
            "parent": f"{NS}:block/{kind}_marking",
            "textures": {"marking": f"{NS}:block/{tex}"},
        })
        write(os.path.join(ASSETS, "blockstates", name + ".json"), {
            "variants": {
                f"facing={f}": ({"model": f"{NS}:block/{name}", "y": y} if y else {"model": f"{NS}:block/{name}"})
                for f, y in rot.items()
            }
        })
        write(os.path.join(ASSETS, "models", "item", name + ".json"), {
            "parent": "minecraft:item/generated",
            "textures": {"layer0": f"{NS}:block/{tex}"},
        })
        write(os.path.join(ASSETS, "items", name + ".json"), {
            "model": {"type": "minecraft:model", "model": f"{NS}:item/{name}"}
        })
        # Material.carpet, no hardness: instant to break, stone sounds (Block's default step sound), no collision,
        # flammable (lava sets fire beside it), pushed by pistons.
        common = {
            "properties": {
                "hardness": 0.0, "explosion_resistance": 0.0, "sounds": "minecraft:stone", "occludes": False,
                "push_reaction": "PUSH_PULL", "ignited_by_lava": True,
            },
            "collision_shapes": {"default": []},
            "components": fuel,
        }
        if kind == "floor":
            # The carpet template: a flat block that pops off when its support goes; the Part keeps the original's
            # rules (a solid top below, the placer's facing).
            decl = {
                "template": "minecraft:white_carpet",
                "state_properties": {"facing": {"type": "enum", "values": ["north", "south", "west", "east"]}},
                "default_state": {"facing": "north"},
                "shapes": {"default": [[0, 0, 0, 1, OUTLINE, 1]]},
                **common,
            }
        else:
            # The ladder template: placed on the clicked side of a wall, or, clicking a floor or ceiling, on the wall
            # the placer looks at; pops off when that wall goes. Not climbable (that is the minecraft:climbable tag).
            decl = {
                "template": "minecraft:ladder",
                "shapes": {"properties": ["facing"], "values": {f: s for f, s in wall_shapes.items()}},
                **common,
            }
        write(os.path.join(DATA, "sunrise", "block", name + ".json"), decl)
        write(os.path.join(DATA, "loot_table", "blocks", name + ".json"), {
            "type": "minecraft:block",
            "pools": [{
                "rolls": 1,
                "entries": [{"type": "minecraft:item", "name": bid}],
                "condition": {"type": "minecraft:survives_explosion"},
            }],
            "random_sequence": f"{NS}:blocks/{name}",
        })
        # Chisel's "Floor blocks" / "Wall blocks" carving groups: any marking of a group turns into any other of it.
        # Sunrise has no Chisel, so the stonecutter does it, one for one.
        write(os.path.join(DATA, "recipe", "stonecutting", name + ".json"), {
            "type": "minecraft:stonecutting",
            "ingredient": f"#{NS}:{kind}_markings",
            "result": {"id": bid, "count": 1},
        })

    write(os.path.join(DATA, "sunrise", "item", "chalk.json"), {"template": "minecraft:paper"})
    write(os.path.join(ASSETS, "models", "item", "chalk.json"), {
        "parent": "minecraft:item/generated", "textures": {"layer0": f"{NS}:item/chalk"}})
    write(os.path.join(ASSETS, "items", "chalk.json"), {"model": {"type": "minecraft:model", "model": f"{NS}:item/chalk"}})
    for kind, ids in tags.items():
        write(os.path.join(DATA, "tags", "item", f"{kind}_markings.json"), {"values": ids})
        write(os.path.join(DATA, "tags", "block", f"{kind}_markings.json"), {"values": ids})
    # Material.carpet: running water washes floor markings away (26.3 reads it from this tag, as for carpets). Wall
    # markings are the ladder's: waterloggable, so water fills them instead.
    write(os.path.join(HERE, "data", "minecraft", "tags", "block", "washed_away_by_fluids.json"),
          {"replace": False, "values": [f"#{NS}:floor_markings"]})
    write(os.path.join(DATA, "sunrise", "creative_tab", "main.json"), {
        "title": "itemGroup.modernmarkings.modernmarkings", "icon": "modernmarkings:chalk", "items": tab})

    # ModRecipes: one paper on one oak plank (ItemStack(Blocks.planks) is meta 0), 64 markings.
    write(os.path.join(DATA, "recipe", "floor_marking_exit.json"), {
        "type": "minecraft:crafting_shaped", "category": "building",
        "key": {"X": "minecraft:paper", "Y": "minecraft:oak_planks"}, "pattern": ["X", "Y"],
        "result": {"id": f"{NS}:floor_marking_exit", "count": 64}})
    write(os.path.join(DATA, "recipe", "wall_marking_exit.json"), {
        "type": "minecraft:crafting_shaped", "category": "building",
        "key": {"X": "minecraft:paper", "Y": "minecraft:oak_planks"}, "pattern": ["XY"],
        "result": {"id": f"{NS}:wall_marking_exit", "count": 64}})

    write(os.path.join(ASSETS, "lang", "en_us.json"), en)
    write(os.path.join(HERE, "src", "blocks.rs"), "\n".join([
        "// Generated by tools/gen.py from the original's ModBlocks.java: do not edit.",
        "",
        "/// The floor markings (`MarkingFloor`), in creative-tab order.",
        "pub(crate) const FLOOR: &[&str] = &[",
        *[f'    "{NS}:{n}",' for k, n, _ in bl if k == "floor"],
        "];",
        "",
        "/// The wall markings (`MarkingWall`), in creative-tab order. The ladder template places them, so only the",
        "/// tests and tools/guide.py read this list.",
        "#[cfg_attr(not(test), allow(dead_code))]",
        "pub(crate) const WALL: &[&str] = &[",
        *[f'    "{NS}:{n}",' for k, n, _ in bl if k == "wall"],
        "];",
        "",
    ]))
    print(f"{len(bl)} blocks ({len(tags['floor'])} floor, {len(tags['wall'])} wall), {len(used) + 1} textures")


if __name__ == "__main__":
    main()
