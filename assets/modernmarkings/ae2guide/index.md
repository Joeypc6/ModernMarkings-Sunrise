---
navigation:
  title: Modern Markings
  icon: modernmarkings:floor_marking_yellow_arrow
  position: 0
---

# Modern Markings

Flat markings for floors and walls: road and factory lines, arrows, hazard stripes, warning signs, letters, numbers
and voltage signs. There are 87 floor markings and 83 wall markings. They are thin overlays with no
collision, so you walk over and through them, and they break instantly.

<GameScene zoom="2" interactive={true}>
  <ImportStructure src="scenes/showcase.snbt" />
  <IsometricCamera yaw="200" pitch="45" />
</GameScene>

## Getting markings

One paper on one oak plank makes 64 Exit floor markings; paper beside the plank makes 64 Exit wall markings.

<RecipeFor id="floor_marking_exit" />

<RecipeFor id="wall_marking_exit" />

Turn any floor marking into any other floor marking, and any wall marking into any other wall marking, one for one in
a **stonecutter**.

<Recipe id="modernmarkings:stonecutting/floor_marking_yellow_arrow" />

Every marking also burns in a furnace, for 4 ticks.

## Pages

<SubPages />
