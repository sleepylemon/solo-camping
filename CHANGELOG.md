# Changelog

## 0.01b — Foundation cleanup
- Grouped active scripts by feature. Extracted navigation, movement rules, placement checks, campfire state and world rendering.
- Unified HUD and keyboard context actions, including the gameplay regression tests.
- Added five gear resources for names, ground footprints and packed atlas frames.
- Preserved controls, artwork, active scene path and the legacy prototype.

## 0.01a — Coffee corner and camp interaction
- Unpacked coffee station is drawn as four miniature, muted pixel-art tools on a folding table, with two orientations and day/night palettes.
- The camp table occupies two map cells (2×1 or 1×2); rotate it before placing. Both cells participate in navigation, selection and packing.
- Vintage brown coffee field bag and hand-anchored carry animation.
- Context-sensitive bottom HUD: only available actions, at most two buttons, compact status when idle.
- Portrait camera zoom reduced from 3.0× to 2.7×; landscape remains 1.0×.
- Previous grinder, pour-over, fire ambience, wood and camping gameplay retained.
- Web deployment exposes version and exact build commit in `version.json`.
