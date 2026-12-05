---
navigation:
  parent: index.md
  title: Placing Markings
  icon: modernmarkings:wall_marking_warning_danger
  position: 10
---

# Placing Markings

**Floor markings** go on top of a block with a solid top surface. The top of the marking points the way you are
looking as you place it, so an arrow points away from you. A floor marking drops as an item when the block under it
is removed.

**Wall markings** go on the side of a solid block. Look at a wall and click it: the marking faces you. If you click the
floor or ceiling instead, the marking stands at the edge of the space nearest you, as in the original, and drops at
the next change nearby unless a block is behind it. A wall marking drops as an item when the block behind it goes.

Markings have no collision: players, mobs and items pass through them. Water and lava wash markings away. Glass,
ice and leaves cannot hold them. A piston pushes them, and a marking pushed off its support drops.

<GameScene zoom="3" interactive={true}>
  <ImportStructure src="scenes/placing.snbt" />
  <IsometricCamera yaw="200" pitch="30" />
</GameScene>
