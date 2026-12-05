---
navigation:
  title: Modern Markings
---

# Modern Markings

Flache Markierungen für Böden und Wände: Straßen- und Fabriklinien, Pfeile, Warnstreifen, Warnschilder, Buchstaben,
Ziffern und Spannungsschilder. Es gibt 87 Bodenmarkierungen und 83 Wandmarkierungen. Sie sind dünne Auflagen
ohne Kollision: Man läuft über und durch sie, und sie gehen sofort kaputt.

<GameScene zoom="2" interactive={true}>
  <ImportStructure src="scenes/showcase.snbt" />
  <IsometricCamera yaw="200" pitch="45" />
</GameScene>

## Markierungen herstellen

Ein Papier auf beliebigen Brettern ergibt 64 Ausgang-Bodenmarkierungen; Papier neben den Brettern ergibt 64
Ausgang-Wandmarkierungen.

<RecipeFor id="floor_marking_exit" />

<RecipeFor id="wall_marking_exit" />

Im **Steinschneider** wird jede Bodenmarkierung zu jeder anderen Bodenmarkierung und jede Wandmarkierung zu jeder
anderen Wandmarkierung, eins zu eins.

<Recipe id="modernmarkings:stonecutting/floor_marking_yellow_arrow" />

Jede Markierung brennt außerdem 4 Ticks lang im Ofen.

## Seiten

<SubPages />
