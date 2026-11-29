---
navigation:
  title: Markierungen setzen
---

# Markierungen setzen

**Bodenmarkierungen** kommen auf einen Block mit fester Oberseite. Die Oberkante der Markierung zeigt in die Richtung,
in die du beim Setzen schaust: Ein Pfeil zeigt von dir weg. Wird der Block darunter entfernt, fällt die Markierung als
Gegenstand ab.

**Wandmarkierungen** kommen an die Seite eines festen Blocks. Klicke auf die Seite einer Wand, oder klicke auf Boden
oder Decke, während du auf eine Wand schaust: Die Markierung zeigt zu dir. Wird der Block dahinter entfernt, fällt sie
als Gegenstand ab.

Markierungen haben keine Kollision: Spieler, Kreaturen und Gegenstände gehen durch sie hindurch. Fließendes Wasser
spült Bodenmarkierungen weg. Ein Kolben schiebt sie, und eine Markierung ohne Halt fällt ab.

<GameScene zoom="3" interactive={true}>
  <ImportStructure src="scenes/placing.snbt" />
  <IsometricCamera yaw="200" pitch="30" />
</GameScene>
