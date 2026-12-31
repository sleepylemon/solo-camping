# Solo Camping asset catalogue

Original atmospheric miniature pixel art. All in-game PNGs use RGBA transparency.
Use nearest-neighbor filtering, no smoothing or fractional scaling.

| Set | Files | Canvas | Ground anchor | Variants |
| --- | --- | --- | --- | --- |
| Pine | sprites/forest/pine_*.png | 40×64 px | (20,58) | 3 sizes × day/night |
| Tent | sprites/camping/tent_*.png | 44×44 px | (22,35) | day/night |
| Terrain | tiles/terrain_{day,night}.png | 512×192 px atlas | (16,8) per tile | 4 variants, land/water edge masks, dirt, 3 road lanes |
| Wood | sprites/wood/wood_{day,night}.png | 200×32 px atlas | (20,23) per frame | stump, large, medium, small, axe |
| Camper | sprites/camper/uncle_{day,night}.png | 160×320 px atlas | (16,35) per 32×40 frame | 8 directions, idle + 4 walk frames |
| SUV | sprites/equipment/suv_{day,night}.png | 192×64 atlas (2 × 96×64) | (48,45) | trunk open/closed |
| Gear | sprites/equipment/gear_{day,night}.png | 240×40 atlas (6 × 40×40) | (20,31) | tent bag, fire kit, folded/deployed furniture |

Tiles remain 32×16 logical pixels (64×32 at 2×). Each sprite's anchor is
its ground position, so the existing Y/depth sorting continues to work.
The fire and animated water ripples are still drawn in GDScript. Artwork can be edited in Aseprite or regenerated
with `python tools/generate_forest_pack.py`, `python tools/generate_terrain.py`, `python tools/generate_wood.py`, `python tools/generate_camper.py`, and `python tools/generate_equipment.py` (requires Pillow).

[See the day and night palette preview](../docs/forest-pack-preview.png).

[Uncle Camper day/night sprite preview](../docs/uncle-camper-preview.png).

[SUV and gear preview](../docs/suv-equipment-preview.png).

## Grinder mini game
- `sprites/coffee/grinder/`: six original faded-pastel 1x PNGs (body 64×64,
  beans 48×12 atlas, crank, hub, knob, cloth), generated with
  `python tools/generate_grinder.py` using Pillow. The crank/knob are separate
  from the empty hopper; bean layer shrinks according to coffee progress.
- `audio/coffee/grinder_loop.wav` (1.74s) and `grinder_complete.wav` (0.50s):
  original Sound-generated nonmusical Foley, edited as mono PCM16 24 kHz.
  Loop pitch/volume are driven by accepted gestures in grinder_audio.gd.

## Pour-over mini game
- `sprites/coffee/pour/`: original dripper, grounds grain and kettle sprites
  authored by `tools/generate_pour.py`. Wetness, bloom bubbles and directed
  water stream drawn in `pour_art.gd`, not baked into art.
- `audio/coffee/pour_stream.wav`, `pour_drain.wav`, `pour_complete.wav`:
  original Sound-generated water Foley, edited to 24 kHz mono PCM16 with
  loop crossfades for stream and drawdown.

## Campfire ambience
- `audio/campfire/crackle.wav`: original Sound-generated nonmusical campfire
  Foley, 12.4-second crossfaded loop, mono PCM16 24 kHz. Range and fade are
  controlled by `scripts/campsite/campfire_audio.gd`.

## v0.01a world coffee gear
- `sprites/equipment/coffee_table_{day,night}.png`: 256×56 atlas, four
  64×56 frames (base X / coffee tools X / base Y / coffee tools Y). The first
  grid cell center is frame anchor (32,40); extension at (+16,+8) unrotated
  or (-16,+8) rotated. Base and kit render separately, with optional burner
  glow only while heating.
- `sprites/equipment/coffee_bag_{day,night}.png`: original brown canvas
  field bag B, 14×14 transparent PNG. Packed art at full size, carry rendered
  10×10 with hand anchor, directional layering and walk-cycle bob.
- `python tools/generate_coffee_gear.py` regenerates all four sprites.
