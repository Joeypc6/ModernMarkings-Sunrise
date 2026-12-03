<img src="docs/images/icon.png" alt="Modern Markings icon" width="96" align="right">

# Modern Markings for Sunrise

**Dev 814d486 alpha.** [v0.4.1-alpha.1](https://github.com/Joeypc6/ModernMarkings-Sunrise/releases/tag/v0.4.1-alpha.1) passed standalone gameplay and reload checks on [Sunrise Dev 814d486](https://github.com/sunrise-org/sunrise/releases/tag/dev-2026-12-02-814d486). Combined GuideME testing is pending because the launcher rejects its built-in JEI dependency stamp. [v0.4.0](https://github.com/Joeypc6/ModernMarkings-Sunrise/releases/tag/v0.4.0) is the stable release for Dev ba1f24e.


![Wall signs for electrical hazards, voltage tiers, first aid and exits above yellow floor arrows](docs/images/1-signs.jpg)

| | |
|---|---|
| ![Yellow floor lines and arrows, white lanes, black-and-white hazard stripes and lettering](docs/images/2-floor.jpg) | ![The W guide with GuideME, captured on v0.4.0](docs/images/3-guide.jpg) |
| Floor markings on Dev 814d486 | The W guide on v0.4.0 |
| ![Stonecutter showing alternate floor-marking patterns, captured on v0.4.0](docs/images/4-stonecutter.jpg) | |
| The stonecutter on v0.4.0 | |

Floor and wall markings for [Sunrise](https://playsunrise.net) (Minecraft Java 26.3): lines, arrows, crossings,
hazard stripes, warning signs, letters, numbers and voltage signs. 87 floor markings and 83 wall markings.

A port of [Modern Markings](https://github.com/GTNewHorizons/ModernMarkings) as played in GregTech: New Horizons
(1.7.10, version 0.4.0, by jurrejelle, based on AminoGlycoSide148's mod), licensed GPL-3.0 like the original. See
`LICENSE` and `NOTICE`.

## How it plays

- **Floor markings** go on a block with a solid top. They turn to face the way you look as you place them, and drop
  when the block under them goes. Running water washes them away.
- **Wall markings** go on the side of a solid block, facing you, and drop when that block goes.
- Markings have no collision and break instantly.
- One paper on an oak plank makes 64 Exit floor markings; paper beside the plank makes 64 Exit wall markings. The
  stonecutter turns any marking into any other of its kind (the original used Chisel). Markings burn for 4 ticks.
- With the optional `guideme` library, W over a marking opens its guide page (English, German, Spanish).

## Layout

- `tools/gen.py` writes every block declaration, model, blockstate, item, loot table, recipe, tag, the creative tab
  and the language file from the original's `ModBlocks.java` and `en_US.lang` (pass the path of a clone of the
  original). `tools/guide.py` writes the W guide.
- `src/lib.rs`: the floor markings' placement rules (the wall markings use the ladder's).

Build with `cargo sunrise-mod build`.
