"""Writes the W guide (GuideME pages in assets/modernmarkings/ae2guide): one page per group of markings, each listing
its markings in `item_ids`, so W over any marking opens its page. Run after tools/gen.py: python -I tools/guide.py"""

import json
import os
import re

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NS = "modernmarkings"
GUIDE = os.path.join(HERE, "assets", NS, "ae2guide")
LANG = json.load(open(os.path.join(HERE, "assets", NS, "lang", "en_us.json"), encoding="utf-8"))


def ids(kind):
    src = open(os.path.join(HERE, "src", "blocks.rs"), encoding="utf-8").read()
    part = src.split("pub(crate) const FLOOR" if kind == "floor" else "pub(crate) const WALL")[1].split("];")[0]
    return re.findall(r'"(modernmarkings:[a-z0-9_]+)"', part)


FLOOR = ids("floor")
WALL = ids("wall")


def name(i):
    return LANG[f"block.{NS}.{i.split(':')[1]}"]


def floor_group(i):
    n = i.split(":")[1]
    if "_letter_" in n:
        return "floor_letters"
    if any(k in n for k in ("noentry", "nostep", "exit", "danger", "redx")):
        return "floor_signs"
    return "floor_lines"


def wall_group(i):
    n = i.split(":")[1]
    if "_voltage_" in n:
        return "wall_voltage"
    if "_letter_" in n or "_number_" in n:
        return "wall_characters"
    return "wall_signs"


PAGES = {
    "index": ("Modern Markings", "modernmarkings:floor_marking_yellow_arrow", 0),
    "placing": ("Placing Markings", "modernmarkings:wall_marking_warning_danger", 10),
    "floor_lines": ("Floor Lines", "modernmarkings:floor_marking_yellow_stripes", 20),
    "floor_signs": ("Floor Signs", "modernmarkings:floor_marking_noentry", 30),
    "floor_letters": ("Floor Letters", "modernmarkings:floor_marking_letter_a", 40),
    "wall_signs": ("Wall Signs", "modernmarkings:wall_marking_symbol_radiation", 50),
    "wall_voltage": ("Voltage Signs", "modernmarkings:wall_marking_voltage_hv", 60),
    "wall_characters": ("Wall Letters", "modernmarkings:wall_marking_number_1", 70),
    "chalk": ("Chalk", "modernmarkings:chalk", 80),
}


def front(page, items):
    title, icon, pos = PAGES[page]
    lines = ["---", "navigation:"]
    if page != "index":
        lines.append("  parent: index.md")
    lines += [f"  title: {title}", f"  icon: {icon}", f"  position: {pos}"]
    if items:
        lines.append("item_ids:")
        lines += [f"- {i}" for i in items]
    lines.append("---")
    return "\n".join(lines) + "\n\n"


def grid(items):
    return "<ItemGrid>\n" + "".join(f'  <ItemIcon id="{i}" />\n' for i in items) + "</ItemGrid>\n"


def names_list(items):
    return "\n".join(f"- {name(i)}" for i in items) + "\n"


def write(page, text):
    with open(os.path.join(GUIDE, page + ".md"), "w", encoding="utf-8", newline="\n") as f:
        f.write(text)


SCENE_INDEX = """<GameScene zoom="2" interactive={{true}}>
  <ImportStructure src="{root}scenes/showcase.snbt" />
  <IsometricCamera yaw="200" pitch="45" />
</GameScene>"""
SCENE_PLACING = """<GameScene zoom="3" interactive={{true}}>
  <ImportStructure src="{root}scenes/placing.snbt" />
  <IsometricCamera yaw="200" pitch="30" />
</GameScene>"""
RECIPES = """<RecipeFor id="floor_marking_exit" />

<RecipeFor id="wall_marking_exit" />"""
CUTTER = '<Recipe id="modernmarkings:stonecutting/floor_marking_yellow_arrow" />'


def texts():
    en = {
        "titles": {p: v[0] for p, v in PAGES.items()},
        "index": """# Modern Markings

Flat markings for floors and walls: road and factory lines, arrows, hazard stripes, warning signs, letters, numbers
and voltage signs. There are {floor} floor markings and {wall} wall markings. They are thin overlays with no
collision, so you walk over and through them, and they break instantly.

""" + SCENE_INDEX.format(root="") + """

## Getting markings

One paper on any planks makes 64 Exit floor markings; paper beside the planks makes 64 Exit wall markings.

""" + RECIPES + """

Turn any floor marking into any other floor marking, and any wall marking into any other wall marking, one for one in
a **stonecutter**.

""" + CUTTER + """

Every marking also burns in a furnace, for 4 ticks.

## Pages

<SubPages />
""",
        "placing": """# Placing Markings

**Floor markings** go on top of a block with a solid top surface. The top of the marking points the way you are
looking as you place it, so an arrow points away from you. A floor marking drops as an item when the block under it
is removed.

**Wall markings** go on the side of a solid block. Look at a wall and click it: the marking faces you. If you click the
floor or ceiling instead, the marking stands at the edge of the space nearest you, as in the original, and drops at
the next change nearby unless a block is behind it. A wall marking drops as an item when the block behind it goes.

Markings have no collision: players, mobs and items pass through them. Water and lava wash markings away. Glass,
ice and leaves cannot hold them. A piston pushes them, and a marking pushed off its support drops.

""" + SCENE_PLACING.format(root="") + "\n",
        "intro": {
            "floor_lines": "Lines, lanes, crossings, turns, ends and arrows in white, yellow, green, blue, red and "
            "orange, to lay out roads, conveyor paths and work areas. Turn each one by facing the way it should point "
            "as you place it.",
            "floor_signs": "Floor signs that warn or guide: no entry, no step, exit, danger zones and a red cross.",
            "floor_letters": "The letters A to Z, to write on the floor. Each letter reads the right way up for "
            "someone looking the way you looked when you placed it.",
            "wall_signs": "Signs and symbols for walls: exits, first aid, fire extinguishers, hazard symbols "
            "(chemical, electric, fire, fluid, frost, gears, laser, magic, mob, pinch, radiation), production and "
            "storage areas, arrows and hazard stripes.",
            "wall_voltage": "Voltage signs for power lines and machines: every GregTech tier from LV to MAX, plus EU, "
            "FE, RF and PERT.",
            "wall_characters": "The letters A to Z, the digits 0 to 9 and No, Numero, dash, comma and period, to "
            "write room names and numbers on walls.",
            "chalk": "Chalk is the icon of the Modern Markings creative tab. It has no use and no recipe, as in the "
            "original mod.",
        },
        "cutter_floor": "Make them in a stonecutter from any other floor marking. See [Placing Markings](placing.md).",
        "cutter_wall": "Make them in a stonecutter from any other wall marking. See [Placing Markings](placing.md).",
    }
    de = {
        "titles": {
            "index": "Modern Markings", "placing": "Markierungen setzen", "floor_lines": "Bodenlinien",
            "floor_signs": "Bodenschilder", "floor_letters": "Bodenbuchstaben", "wall_signs": "Wandschilder",
            "wall_voltage": "Spannungsschilder", "wall_characters": "Wandbuchstaben", "chalk": "Kreide",
        },
        "index": """# Modern Markings

Flache Markierungen für Böden und Wände: Straßen- und Fabriklinien, Pfeile, Warnstreifen, Warnschilder, Buchstaben,
Ziffern und Spannungsschilder. Es gibt {floor} Bodenmarkierungen und {wall} Wandmarkierungen. Sie sind dünne Auflagen
ohne Kollision: Man läuft über und durch sie, und sie gehen sofort kaputt.

""" + SCENE_INDEX.format(root="") + """

## Markierungen herstellen

Ein Papier auf beliebigen Brettern ergibt 64 Ausgang-Bodenmarkierungen; Papier neben den Brettern ergibt 64
Ausgang-Wandmarkierungen.

""" + RECIPES + """

Im **Steinschneider** wird jede Bodenmarkierung zu jeder anderen Bodenmarkierung und jede Wandmarkierung zu jeder
anderen Wandmarkierung, eins zu eins.

""" + CUTTER + """

Jede Markierung brennt außerdem 4 Ticks lang im Ofen.

## Seiten

<SubPages />
""",
        "placing": """# Markierungen setzen

**Bodenmarkierungen** kommen auf einen Block mit fester Oberseite. Die Oberkante der Markierung zeigt in die Richtung,
in die du beim Setzen schaust: Ein Pfeil zeigt von dir weg. Wird der Block darunter entfernt, fällt die Markierung als
Gegenstand ab.

**Wandmarkierungen** kommen an die Seite eines festen Blocks. Schau auf eine Wand und klicke sie an: Die Markierung
zeigt zu dir. Klickst du stattdessen auf Boden oder Decke, steht sie wie im Original an der dir nächsten Kante und
fällt bei der nächsten Änderung ab, wenn dahinter kein Block ist. Ohne den Block dahinter fällt sie als Gegenstand ab.

Markierungen haben keine Kollision: Spieler, Kreaturen und Gegenstände gehen durch sie hindurch. Wasser und Lava
spülen Markierungen weg. Glas, Eis und Laub halten sie nicht. Ein Kolben schiebt sie, und eine Markierung ohne Halt fällt ab.

""" + SCENE_PLACING.format(root="") + "\n",
        "intro": {
            "floor_lines": "Linien, Spuren, Kreuzungen, Kurven, Enden und Pfeile in Weiß, Gelb, Grün, Blau, Rot und "
            "Orange, um Straßen, Förderwege und Arbeitsbereiche anzulegen. Schau beim Setzen in die Richtung, in die "
            "sie zeigen sollen.",
            "floor_signs": "Bodenschilder, die warnen oder leiten: Kein Zutritt, Nicht betreten, Ausgang, Gefahrenzonen "
            "und ein rotes Kreuz.",
            "floor_letters": "Die Buchstaben A bis Z, um auf den Boden zu schreiben. Jeder Buchstabe steht richtig "
            "herum für jemanden, der in die Richtung schaut, in die du beim Setzen geschaut hast.",
            "wall_signs": "Schilder und Symbole für Wände: Ausgänge, Erste Hilfe, Feuerlöscher, Gefahrensymbole "
            "(Chemie, Strom, Feuer, Flüssigkeit, Frost, Zahnräder, Laser, Magie, Kreaturen, Quetschgefahr, Strahlung), "
            "Produktions- und Lagerbereiche, Pfeile und Warnstreifen.",
            "wall_voltage": "Spannungsschilder für Leitungen und Maschinen: jede GregTech-Stufe von LV bis MAX, dazu "
            "EU, FE, RF und PERT.",
            "wall_characters": "Die Buchstaben A bis Z, die Ziffern 0 bis 9 sowie No, Nummernzeichen, Strich, Komma "
            "und Punkt, um Räume an Wänden zu beschriften und zu nummerieren.",
            "chalk": "Kreide ist das Symbol des Modern-Markings-Kreativtabs. Wie im Original hat sie keine Verwendung "
            "und kein Rezept.",
        },
        "cutter_floor": "Herstellung im Steinschneider aus jeder anderen Bodenmarkierung. Siehe "
        "[Markierungen setzen](placing.md).",
        "cutter_wall": "Herstellung im Steinschneider aus jeder anderen Wandmarkierung. Siehe "
        "[Markierungen setzen](placing.md).",
    }
    es = {
        "titles": {
            "index": "Modern Markings", "placing": "Colocar marcas", "floor_lines": "Líneas de suelo",
            "floor_signs": "Señales de suelo", "floor_letters": "Letras de suelo",
            "wall_signs": "Señales de pared", "wall_voltage": "Señales de voltaje",
            "wall_characters": "Letras de pared", "chalk": "Tiza",
        },
        "index": """# Modern Markings

Marcas planas para suelos y paredes: líneas de carretera y de fábrica, flechas, franjas de peligro, señales de
advertencia, letras, números y señales de voltaje. Hay {floor} marcas de suelo y {wall} marcas de pared. Son capas
finas sin colisión: se pasa por encima y a través de ellas, y se rompen al instante.

""" + SCENE_INDEX.format(root="") + """

## Conseguir marcas

Un papel sobre cualquier tablón da 64 marcas de suelo de salida; el papel al lado del tablón da 64 marcas de pared
de salida.

""" + RECIPES + """

En un **cortapiedras**, cualquier marca de suelo se convierte en cualquier otra marca de suelo, y cualquier marca de
pared en cualquier otra marca de pared, una por una.

""" + CUTTER + """

Además, cada marca arde 4 ticks en un horno.

## Páginas

<SubPages />
""",
        "placing": """# Colocar marcas

Las **marcas de suelo** van encima de un bloque con la cara superior sólida. La parte de arriba de la marca apunta
hacia donde miras al colocarla: una flecha apunta en dirección contraria a ti. Si se quita el bloque de debajo, la
marca cae como objeto.

Las **marcas de pared** van en el lado de un bloque sólido. Mira una pared y haz clic en ella: la marca queda mirando
hacia ti. Si haces clic en el suelo o el techo, queda en el borde más cercano a ti, como en el original, y cae con el
siguiente cambio si detrás no hay bloque. Si se quita el bloque de detrás, cae como objeto.

Las marcas no tienen colisión: jugadores, criaturas y objetos las atraviesan. El agua y la lava se llevan las
marcas. El vidrio, el hielo y las hojas no las sostienen. Un pistón las empuja, y una marca que se queda sin apoyo cae.

""" + SCENE_PLACING.format(root="") + "\n",
        "intro": {
            "floor_lines": "Líneas, carriles, cruces, curvas, finales y flechas en blanco, amarillo, verde, azul, rojo "
            "y naranja, para trazar carreteras, rutas de transporte y zonas de trabajo. Al colocarlas, mira hacia "
            "donde deben apuntar.",
            "floor_signs": "Señales de suelo que avisan o guían: prohibido el paso, no pisar, salida, zonas de peligro "
            "y una cruz roja.",
            "floor_letters": "Las letras de la A a la Z, para escribir en el suelo. Cada letra se lee al derecho para "
            "quien mira hacia donde mirabas al colocarla.",
            "wall_signs": "Señales y símbolos para paredes: salidas, primeros auxilios, extintores, símbolos de "
            "peligro (químico, eléctrico, fuego, fluido, frío, engranajes, láser, magia, criaturas, atrapamiento, "
            "radiación), zonas de producción y almacén, flechas y franjas de peligro.",
            "wall_voltage": "Señales de voltaje para cables y máquinas: cada nivel de GregTech de LV a MAX, más EU, "
            "FE, RF y PERT.",
            "wall_characters": "Las letras de la A a la Z, los dígitos del 0 al 9 y No, Numero, guion, coma y punto, "
            "para rotular y numerar salas en las paredes.",
            "chalk": "La tiza es el icono de la pestaña creativa de Modern Markings. Como en el original, no tiene uso "
            "ni receta.",
        },
        "cutter_floor": "Se hacen en un cortapiedras a partir de cualquier otra marca de suelo. Mira "
        "[Colocar marcas](placing.md).",
        "cutter_wall": "Se hacen en un cortapiedras a partir de cualquier otra marca de pared. Mira "
        "[Colocar marcas](placing.md).",
    }
    return {"en_us": en, "de_de": de, "es_es": es}


TEXT = texts()


def main():
    os.makedirs(os.path.join(GUIDE, "scenes"), exist_ok=True)
    groups = {p: [] for p in PAGES}
    for i in FLOOR:
        groups[floor_group(i)].append(i)
    for i in WALL:
        groups[wall_group(i)].append(i)
    groups["chalk"].append("modernmarkings:chalk")

    for lang, t in TEXT.items():
        sub = "" if lang == "en_us" else "_" + lang
        if sub:
            os.makedirs(os.path.join(GUIDE, sub), exist_ok=True)

        def out(page, text, sub=sub):
            with open(os.path.join(GUIDE, sub, page + ".md"), "w", encoding="utf-8", newline="\n") as f:
                f.write(text)

        def head(page, items, t=t, lang=lang):
            # The English page carries the navigation and item_ids; a translation only its own title.
            if lang == "en_us":
                return front(page, items)
            return "---\nnavigation:\n  title: " + t["titles"][page] + "\n---\n\n"

        out("index", head("index", []) + t["index"].replace("{floor}", str(len(FLOOR))).replace("{wall}", str(len(WALL))))
        out("placing", head("placing", []) + t["placing"])
        for page in ("floor_lines", "floor_signs", "floor_letters", "wall_signs", "wall_voltage", "wall_characters",
                     "chalk"):
            items = groups[page]
            body = head(page, items) + "# " + t["titles"][page] + "\n\n" + t["intro"][page] + "\n\n" + grid(items)
            if page != "chalk":
                body += "\n" + t["cutter_floor" if page.startswith("floor") else "cutter_wall"] + "\n"
            out(page, body)

    # index.json: every item's page, and the navigation (also in the front matter).
    index = {"items": {}, "titles": {}, "parents": {}, "positions": {}, "icons": {}, "categories": {}}
    for page, items in groups.items():
        for i in items:
            index["items"][i] = page + ".md"
    for page, (title, icon, pos) in PAGES.items():
        index["titles"][page + ".md"] = title
        for lang, t in TEXT.items():
            if lang != "en_us":
                index.setdefault("titles_" + lang, {})[page + ".md"] = t["titles"][page]
        index["positions"][page + ".md"] = str(pos)
        index["icons"][page + ".md"] = icon
        if page != "index":
            index["parents"][page + ".md"] = "index.md"
    with open(os.path.join(GUIDE, "index.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(index, f, indent=2)
        f.write("\n")
    with open(os.path.join(GUIDE, "guide.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump({"title": "Modern Markings", "start": "index.md"}, f)

    scenes()
    print({p: len(v) for p, v in groups.items()})


def snbt(path, size, blocks):
    palette = []
    out = []
    for pos, block, props in blocks:
        entry = (block, tuple(sorted(props.items())))
        if entry not in palette:
            palette.append(entry)
        out.append((pos, palette.index(entry)))

    def pal(b, p):
        if p:
            return '{Name:"%s",Properties:{%s}}' % (b, ",".join(f'{k}:"{v}"' for k, v in p))
        return '{Name:"%s"}' % b

    text = "{\n  DataVersion: 4325,\n  size: [%d, %d, %d],\n  palette: [\n%s\n  ],\n  blocks: [\n%s\n  ],\n  entities: []\n}\n" % (
        *size,
        ",\n".join("    " + pal(b, p) for b, p in palette),
        ",\n".join("    {pos:[%d,%d,%d],state:%d}" % (*p, s) for p, s in out),
    )
    with open(os.path.join(GUIDE, "scenes", path), "w", encoding="utf-8", newline="\n") as f:
        f.write(text)


def scenes():
    m = lambda n: f"{NS}:{n}"
    # A factory corner: a grey floor with a yellow lane and an arrow, a hazard border, and signs on the back wall.
    blocks = []
    for x in range(5):
        for z in range(5):
            blocks.append(((x, 0, z), "minecraft:smooth_stone", {}))
    for x in range(5):
        for y in (1, 2):
            blocks.append(((x, y, 0), "minecraft:light_gray_concrete", {}))
    floor = [
        ((2, 1, 4), "floor_marking_yellow_singleline", "north"),
        ((2, 1, 3), "floor_marking_yellow_singleline", "north"),
        ((2, 1, 2), "floor_marking_yellow_t_crossing", "north"),
        ((1, 1, 2), "floor_marking_yellow_singleline", "east"),
        ((3, 1, 2), "floor_marking_yellow_arrow", "east"),
        ((0, 1, 4), "floor_marking_yellow_hazardline", "north"),
        ((4, 1, 4), "floor_marking_noentry", "north"),
        ((0, 1, 1), "floor_marking_letter_a", "north"),
        ((4, 1, 1), "floor_marking_exit", "north"),
    ]
    for pos, n, f in floor:
        blocks.append((pos, m(n), {"facing": f}))
    wall = [
        ((0, 2, 1), "wall_marking_symbol_electric"),
        ((1, 2, 1), "wall_marking_voltage_hv"),
        ((3, 2, 1), "wall_marking_first_aid"),
        ((4, 2, 1), "wall_marking_exit"),
        ((2, 2, 1), "wall_marking_warning_danger"),
    ]
    for pos, n in wall:
        blocks.append((pos, m(n), {"facing": "south"}))
    snbt("showcase.snbt", (5, 3, 5), blocks)

    # Placing: one floor arrow each way, and a wall marking on each side of a pillar.
    blocks = [((x, 0, z), "minecraft:smooth_stone", {}) for x in range(5) for z in range(5)]
    blocks += [((2, y, 2), "minecraft:stone_bricks", {}) for y in (1, 2)]
    for pos, f in (((2, 1, 0), "north"), ((4, 1, 2), "east"), ((2, 1, 4), "south"), ((0, 1, 2), "west")):
        blocks.append((pos, m("floor_marking_white_arrow"), {"facing": f}))
    for pos, f in (((2, 2, 1), "north"), ((3, 2, 2), "east"), ((2, 2, 3), "south"), ((1, 2, 2), "west")):
        blocks.append((pos, m("wall_marking_arrowright"), {"facing": f}))
    snbt("placing.snbt", (5, 3, 5), blocks)


if __name__ == "__main__":
    main()
