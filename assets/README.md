# Solo Camping asset catalogue

Original atmospheric miniature pixel art. All in-game PNGs use RGBA transparency.
Use nearest-neighbor filtering, no smoothing or fractional scaling.

| Set | Files | Canvas | Ground anchor | Variants |
| --- | --- | --- | --- | --- |
| Pine | sprites/forest/pine_*.png | 40×64 px | (20,58) | 3 sizes × day/night |
| Tent | sprites/camping/tent_*.png | 44×44 px | (22,35) | day/night |

Tiles remain 32×16 logical pixels (64×32 at 2×). Each sprite's anchor is
its ground position, so the existing Y/depth sorting continues to work.
These are the first original sprites; terrain, camper, fire and water animation
are still drawn in GDScript. Artwork can be edited in Aseprite or regenerated
with `python tools/generate_forest_pack.py` (requires Pillow).

[See the day and night palette preview](../docs/forest-pack-preview.png).
