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

**Wall markings** go on the side of a solid block. Click the side of a wall, or click the floor or ceiling while you
look at a wall, and the marking faces you. A wall marking drops as an item when the block behind it is removed.

Markings have no collision: players, mobs and items pass through them. Running water washes floor markings away.
A piston pushes them, and a marking pushed off its support drops.

<GameScene zoom="3" interactive={true}>
  <ImportStructure src="scenes/placing.snbt" />
  <IsometricCamera yaw="200" pitch="30" />
</GameScene>
