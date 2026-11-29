//! Modern Markings (GTNH's 1.7.10 fork, GPL-3.0) for Sunrise's mod API: thin floor and wall markings.
//!
//! The blocks, models, recipes and fuel value are data (`tools/gen.py`, from the original's `ModBlocks.java`). The
//! wall markings are wholly the ladder template's (`MarkingWall`: on the clicked side of a wall, or on the wall the
//! placer looks at; dropped when that wall goes). This Part keeps the floor markings' own rules (`MarkingFloor`):
//! - `onBlockPlacedBy`: the marking turns to the placer's horizontal facing, its texture's top pointing where they
//!   looked;
//! - `canPlaceBlockAt` / `onNeighborBlockChange`: it needs a solid top surface below and drops itself when that goes.

mod blocks;

use mod_api::*;

#[derive(Default)]
struct Mod;

/// The floor markings' Part.
struct Floor;

#[mod_api::sunrise_mod]
impl Hooks for Mod {
    fn register(&self, r: &mut dyn Registrar, _cx: &RegistrationContext) {
        for id in blocks::FLOOR {
            let key = r.block_key(id);
            r.block_part(key, Floor);
        }
    }
}

/// `MathHelper.floor_double(yaw * 4 / 360 + 0.5) & 3` on the normalised yaw: 0 south, 1 west, 2 north, 3 east, the
/// placer's horizontal facing.
pub(crate) fn facing_from_yaw(yaw: f32) -> &'static str {
    let mut yaw = yaw % 360.0;
    if yaw < 0.0 {
        yaw += 360.0;
    }
    match ((f64::from(yaw) * 4.0 / 360.0 + 0.5).floor() as i64) & 3 {
        0 => "south",
        1 => "west",
        2 => "north",
        _ => "east",
    }
}

fn direction_name(direction: Direction) -> Option<&'static str> {
    match direction {
        Direction::North => Some("north"),
        Direction::South => Some("south"),
        Direction::West => Some("west"),
        Direction::East => Some("east"),
        _ => None,
    }
}

#[mod_api::sunrise_part]
impl BlockPart for Floor {
    /// `onBlockPlacedBy`: the placer's facing. Both sides answer it alike, so the client's prediction is the server's.
    fn state_for_placement(&self, level: LevelSide<'_>, event: &mut StateForPlacementEvent<'_>) -> Option<Option<BlockState>> {
        let (LevelSide::Server(level) | LevelSide::Client(level)) = level;
        let facing = match event.context.source {
            PlacementSource::Player { yaw, .. } => facing_from_yaw(yaw),
            PlacementSource::Directional { direction } => direction_name(direction).unwrap_or("north"),
            _ => "north",
        };
        level.state_with_property(event.state, "facing", facing).map(Some)
    }

    /// `canPlaceBlockAt` and `onNeighborBlockChange`: `World.doesBlockHaveSolidTopSurface` below, which is a full,
    /// sturdy top face. The carpet template asks it on placement and on every neighbour change, and drops the marking
    /// when it is false.
    fn can_survive(&self, level: LevelSide<'_>, event: &mut CanSurviveEvent) -> Option<bool> {
        let (LevelSide::Server(level) | LevelSide::Client(level)) = level;
        let below = [event.pos.x, event.pos.y - 1, event.pos.z];
        level.block_face_sturdy(below, BlockFace::Up, SupportType::Full)
    }
}

#[cfg(test)]
mod tests {
    use super::facing_from_yaw;

    #[test]
    fn yaw_to_facing_matches_the_original() {
        // Minecraft yaw: 0 looks south (+z), 90 west, 180 north, 270 east.
        assert_eq!(facing_from_yaw(0.0), "south");
        assert_eq!(facing_from_yaw(44.9), "south");
        assert_eq!(facing_from_yaw(45.1), "west");
        assert_eq!(facing_from_yaw(90.0), "west");
        assert_eq!(facing_from_yaw(180.0), "north");
        assert_eq!(facing_from_yaw(-90.0), "east");
        assert_eq!(facing_from_yaw(270.0), "east");
        assert_eq!(facing_from_yaw(-180.0), "north");
        assert_eq!(facing_from_yaw(725.0), "south");
    }

    #[test]
    fn block_lists_are_the_originals() {
        assert_eq!(super::blocks::FLOOR.len(), 87);
        assert_eq!(super::blocks::WALL.len(), 83);
    }
}
