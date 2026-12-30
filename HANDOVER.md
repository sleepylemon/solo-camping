# Solo Camping — developer handover

Read this before adding features. This is the current source of truth for the
prototype in sleepylemon/solo-camping. Keep the game cozy, atmospheric and
miniature (C+D). No survival pressure or enemies. Use Godot 4.8 standard,
GDScript, Compatibility renderer, and a 640×360 logical viewport. Isometric
ground is 32×16 pixels. Web exports are single-threaded.

## Current playable milestone
Milestone 02 — A Day in the Woods. Pine Lake now uses approved grass, dirt,
water and shoreline pixel textures (day/night). Player can select a tree,
approach, chop it, pick up and carry wood, split on the ground, and fuel the
campfire. Existing tent placement and morning/night toggle remain. The camper is now
an original cute middle-aged uncle sprite (ochre beanie, gray moustache, moss jacket,
brown backpack), with an eight-direction idle/walk atlas and day/night palettes.

Arrival & camp setup groundwork for Milestone 03: the scene starts in the
morning beside a parked, original green SUV. Its trunk contains the tent,
fire kit, camp table and chair. All four have one source-of-truth location:
trunk, held, or placed on a tile. Approach the SUV, R to open, choose gear,
walk, R to enter placement mode, and click nearby ground. Pack and return
gear to the trunk; the fire must be doused before packing. Table/chair are
placeable props only for now; coffee brewing and sitting are not implemented.

## Architecture
```text
scenes/campsite/first_campsite.tscn     # active scene
scripts/campsite/
  first_campsite.gd                    # scene orchestration, navigation, selection, animation timing
  campsite_hud.gd                      # UI only, callback injection (no gameplay mutation)
  wood_system.gd                       # pure model: tier, piles, stump state, carry and processing
  wood_art.gd                          # atlas draw helpers for log/stump/axe/carry
  terrain_art.gd                       # edge-mask and terrain atlas drawing
  equipment_system.gd                  # single-location gear model: trunk/held/placed
  equipment_art.gd                     # SUV open/closed and gear atlas
  camper_art.gd                        # character atlas, 8-direction mapping and idle/walk playback
  pixel_art.gd                         # pine/tent textures, fire/effects
assets/
  tiles/                               # terrain day/night atlases
  sprites/forest/, camping/, wood/, camper/, equipment/ # PNG sprites and atlases
tools/                                 # deterministic authoring scripts, Pillow only
tests/
  smoke_test.gd                        # existing camp and movement regression
  wood_test.gd                         # model and end-to-end wood flow
  equipment_test.gd                    # model, SUV reachability and physical unpack / pack / return
docs/wood-design.md                    # gameplay decisions and exact controls
.github/workflows/web.yml              # import, all three tests, export and optional Pages publish
```

Keep rules and wood/equipment inventory mutations in `wood_system.gd` and
`equipment_system.gd`, not in rendering or
UI. The scene coordinates navigation and world placement; avoid adding every
new feature to it. Split new gameplay modules as separate RefCounted scripts
or nodes with simple public methods. HUD is a presentation layer. Render scene
objects sorted by their base (isometric depth). All sprites have fixed anchors
documented in assets/README.md. Retain the old Copilot prototype in main.tscn
and legacy top-level scripts; it is not the current entry point.

## State and invariants
- Grid position: Vector2i; projected by iso() and unproject(). AStarGrid2D is
  initialized once; lake, trees, SUV 3×2 footprint, and placed equipment are solid.
- EquipmentSystem owns each unique item location. Wood and gear share hands;
  scene prevents holding both. SUV footprint is reserved at (12,10) size 3×2;
  rear interaction cell is (14,11). Trunk UI is only accessible from reach.
  Tent/fire cell getters derive from gear model, not duplicate state.
- WoodSystem contains dictionary cell -> pile of tier integers, sorted largest
  first; stump lookup and homogeneous carried tier/count. Log ratios preserve
  1 large = 2 medium = 4 small. Only small wood fuels fire.
- Logs/stumps are passable but block equipment placement. Tree felling clears
  the navigation obstacle only once.
- No global singleton or backend, no disk save. The scene owns its state.
- Input: select via click/tap; R action, Q split one ground piece, G drop.
  Touch follows Godot mouse emulation; avoid processing both events.
- Campfire timer decreases only while lit. Dousing pauses it. Expiry is not
  a fail state. Initial 30 s and +30 s per small piece are tuning values.

## Verify before each commit
```sh
godot --headless --editor --import --quit
godot --headless --script res://tests/smoke_test.gd
godot --headless --script res://tests/wood_test.gd
godot --headless --script res://tests/equipment_test.gd
```
All three headless tests passed during milestone implementation. Test coverage:
projection, movement, tent/fire placement, light toggle, reachability,
chop, stump/nav update, duplicate prevention, carry/drop, split, fuel, and camper atlas
dimensions/direction/frame selection, and SUV/gear ownership and placement.
Headless tests cannot verify appearance or browser/touch usability. Manually
play in Godot and test web/iPad. CI uses matching export templates.
To publish Web, Pages must be enabled; manually run Web build with
publish_pages=true (or download the ordinary artifact).

## Known limitations / next steps
- SUV is parked only, no driving or travel system. Gear trunk has four reusable unique
  physical items, no arbitrary inventory slots or consumables yet. Brewing and sitting
  are next.
- No persistence across restarts, full inventory, chopping block requirement,
  physics simulation or tree regrowth yet. A stump/log pile persists only for
  this session.
- Wood is rendered as simple pixel sprites. Chop/fall is a short scripted
  animation. The uncle has a dedicated idle/walk sprite sheet, but carry and
  axe poses are still overlays; bespoke carrying/chopping frames are future work.
- Tree canopy hit region is approximate, no full pixel hit-test.
- Need refine shoreline corners, add rocks/flowers/bushes as decorative assets,
  more natural dirt transitions, and richer visual feedback.
- Next refactor movement/navigation and equipment placement into independent
  modules when adding more objects. Consider explicit item IDs and save model,
  but do not add complex ECS or backend for a small prototype.
- Test browser/WebGL, touch on iPad and actual art appearance before claiming
  production ready. Prefer small PRs and keep this handover up to date.
