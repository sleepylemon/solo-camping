# Wood gathering and processing

Goal: tactile, relaxed gathering and camp setup without survival pressure.

## Rules (prototype tuning)
- One tree becomes one stump and one large log after a 1.1-second chop animation.
- Large (tier 3) -> 2 medium (tier 2); each medium -> 2 small (tier 1).
- Split one piece at a time, largest first, on a selected ground pile with empty hands.
- Carry homogeneous groups only: one large, two medium, or four small pieces.
- Large and medium wood reduce walking speed; dropping places actual pieces on the current cell.
- Logs and stumps are passable; tent/fire placement cannot overlap either.
- No stamina or tool wear. Axe is assumed available.
- Campfire starts with 30 seconds of fuel, then one small firewood adds 30 seconds; expires harmlessly.
- State lives during the session; no disk persistence.

## Input
Click/tap targets to select and walk adjacent. R = contextual action, Q = split, G = drop.
Buttons mirror those shortcuts. Ground click moves normally. Escape clears selection.
Tree canopy hit-testing is approximate; prioritizes explicit wood/tree/fire tile.
