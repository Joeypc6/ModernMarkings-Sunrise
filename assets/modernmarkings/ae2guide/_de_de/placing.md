---
navigation:
  title: Markierungen setzen
---

# Markierungen setzen

**Bodenmarkierungen** kommen auf einen Block mit fester Oberseite. Die Oberkante der Markierung zeigt in die Richtung,
in die du beim Setzen schaust: Ein Pfeil zeigt von dir weg. Wird der Block darunter entfernt, fällt die Markierung als
Gegenstand ab.

**Wandmarkierungen** kommen an die Seite eines festen Blocks. Schau auf eine Wand und klicke sie an: Die Markierung
zeigt zu dir. Klickst du stattdessen auf Boden oder Decke, steht sie wie im Original an der dir nächsten Kante und
fällt bei der nächsten Änderung ab, wenn dahinter kein Block ist. Ohne den Block dahinter fällt sie als Gegenstand ab.

Markierungen haben keine Kollision: Spieler, Kreaturen und Gegenstände gehen durch sie hindurch. Wasser und Lava
spülen Markierungen weg. Glas, Eis und Laub halten sie nicht. Ein Kolben schiebt sie, und eine Markierung ohne Halt fällt ab.

<GameScene zoom="3" interactive={true}>
  <ImportStructure src="scenes/placing.snbt" />
  <IsometricCamera yaw="200" pitch="30" />
</GameScene>
