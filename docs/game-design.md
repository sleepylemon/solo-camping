# Solo Camping — design notes

## Direction
Atmospheric cozy pixel art: miniature characters and equipment, a quiet and spacious
forest, cool misty colors with contrasting warm camp lights. Isometric 2:1 projection.
A slow-living game, not a survival challenge. No enemies, hunger timers or game over.

## Milestone 01: First Campsite
- 20 × 20 deterministic grid, trees and lakeside clearing
- 32 × 16 logical ground pixels, 640 × 360 internal resolution (2x = 64 × 32 tiles)
- Mouse/tap pathfinding, keyboard movement and camera tracking
- Pitch and pack a tent; make, light and douse a campfire
- Manual morning/night palette switch
- Original pine and tent sprite PNGs, with procedural placeholders for other visuals
- Web export with Compatibility and no threads

## Next
Expand the Pine & Shelter sprite pack with coherent sprite sheets, improve walk animation and touch UX,
add natural sounds (original or licensed), make ambient lighting and weather more expressive,
then design the inventory and daily activities. Test on desktop and iPad early.


## Milestone 02: A Day in the Woods (prototype)
Approved PNG terrain tiles replace procedural ground. Gather wood by chopping
a selected tree, carry logs physically, place them on the ground, split them
into medium and small firewood, and use firewood to keep campfire lit.
See [wood-design.md](wood-design.md) for mechanics and [../HANDOVER.md](../HANDOVER.md)
for current architecture and verification steps.

## Arrival & camp setup (Milestone 03 groundwork)
A stationary SUV is the source of all camping equipment. The player carries
gear from the trunk and physically arranges the scene. See
[equipment-design.md](equipment-design.md). Coffee and cooking come after this
foundation, not yet implemented.
