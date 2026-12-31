# Solo Camping — developer handover

Read this before adding features. This is the current source of truth for the
prototype in sleepylemon/solo-camping. Keep the game cozy, atmospheric and
miniature (C+D). No survival pressure or enemies. Use Godot 4.8 standard,
GDScript, Compatibility renderer, and responsive logical viewports. Landscape
base is 640×360; portrait base is 390×720, expanding to match the window. Isometric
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
fire kit, camp table, chair and coffee box. All five have one source-of-truth location:
trunk, held, or placed on its footprint (coffee bag mounts on the table). Approach the SUV, R to open, choose gear,
walk, R to enter placement mode, and click nearby ground. Pack and return
gear to the trunk; the fire must be doused before packing. Table/chair are
placeable props; the coffee box mounts on the table. R at a chair sits, sips
if holding a cup, or stands. Q packs a vacant chair.

## Pine Lake map revision (approved 30×30)
The arrival map is now 900 cells (previously 400). The lake extends off-grid
along the left shoreline; the campsite clearing is centered at (8,15).
The short, three-tile-wide dirt access road occupies x=23..29, y=2..4,
enters from the right edge, and ends at the parked SUV. No through-road.
The camper starts at (23,5), beside the vehicle. Camera follows the camper at 1× landscape / 2.7× portrait zoom; the concept overview was not a gameplay
camera view.

The authored character grid in `pine_lake_layout.gd` matches the approved
layout; edit its 30 rows (y) and 30 columns (x) to move terrain, trees and
ground decoration. Coordinate constants for arrival/camp/car live there as
well. Dirt road lane rows in the day/night atlas are 9..11. Small rocks and
bushes are decorative only; gear placement hides the decoration. Keep the
start, trunk access and campsite mutually reachable. Altering terrain or
collision requires re-running the map and gear tests.

## Architecture
```text
scenes/campsite/first_campsite.tscn     # active scene
data/equipment/*.tres                  # gear names, footprints and atlas indices
scripts/
  campfire/campfire_audio.gd           # spatial crackle and distance fade
  campfire/campfire_system.gd          # fuel, dousing, relighting and burnout
  coffee/coffee_system.gd              # freeform pour-over state
  coffee/coffee_view.gd                # coffee tabletop and pour gestures
  coffee/grinder/grinder_art.gd        # independent pale pixel sprites, tabletop and bean depletion
  coffee/grinder/grinder_audio.gd      # movement-driven Foley playback
  coffee/grinder/grinder_input.gd      # pure knob hit test and angular motion
  coffee/grinder/grinder_view.gd       # top-down grinder overlay and angular drag
  coffee/pour/pour_art.gd              # pale pixel dripper, kettle, visual wetness
  coffee/pour/pour_audio.gd            # stream, drawdown and completion Foley
  coffee/pour/pour_input.gd            # pure bed hit target, angular motion and wetness
  coffee/pour/pour_view.gd             # dedicated top-down pour-over UI
  equipment/equipment_art.gd           # SUV open/closed and gear atlas
  equipment/equipment_definition.gd    # shared gear resource schema
  equipment/equipment_system.gd        # single-location gear model: trunk/held/placed, table footprint
  equipment/placement_system.gd        # footprint validation and preview search
  interaction/action_context.gd        # pure state-to-available-actions resolver
  interaction/interaction_controller.gd# dispatch revalidated action IDs
  player/camper_art.gd                 # character atlas, 8-direction idle/walk and seated pose
  player/drag_indicator.gd             # input-transparent joystick feedback
  player/drag_move.gd                  # floating joystick gesture state and direction
  player/player_movement.gd            # carry speeds and grid neighbor selection
  ui/campsite_hud.gd                   # adaptive touch/desktop HUD, presentation only
  ui/responsive_layout.gd              # orientation, art mapping and shared UI style
  ui/trunk_view.gd                     # SUV close-up and item hotspots
  wood/wood_art.gd                     # atlas draw helpers for log/stump/axe/carry
  wood/wood_system.gd                  # pure model: tier, piles, stump state, carry and processing
  world/first_campsite.gd              # scene coordination, input, selection and timing
  world/navigation.gd                  # Pine Lake grid, collision and approach paths
  world/pine_lake_layout.gd            # authored map and arrival/road/camp coordinates
  world/pixel_art.gd                   # pine/tent textures, fire/effects
  world/terrain_art.gd                 # terrain atlas, edge mask, road and ground props
  world/world_renderer.gd              # terrain, previews and depth-sorted objects
assets/
  tiles/                               # terrain day/night atlases
  sprites/forest/, camping/, wood/, camper/, equipment/ # PNG sprites and atlases
tools/                                 # deterministic authoring scripts, Pillow only
tests/
  smoke_test.gd                        # existing camp and movement regression
  wood_test.gd                         # model and end-to-end wood flow
  equipment_test.gd                    # model, SUV reachability and physical unpack / pack / return
  map_test.gd                          # layout dimensions, shoreline, road, navigation and atlas
  coffee_test.gd                       # freeform coffee and equipment regression
  seating_test.gd                      # chair/cup/stand/pack and collision
  responsive_test.gd                   # phone/tablet/desktop resize, hotspot gestures and UI bounds
  drag_test.gd                         # joystick movement, tap, collision and UI routing
  grinder_test.gd                      # close-up input, bean visual depletion and brewing
  grinder_input_test.gd                # pure gesture validation
  grinder_audio_test.gd                # motion audio lifecycle and resource validation
  pour_test.gd                         # viewport input and full brew handoff
  pour_input_test.gd                   # pure bed pointer and wetness tests
  pour_audio_test.gd                   # stream/drain audio lifecycle
  campfire_audio_test.gd               # spatial campfire ambience
  action_context_test.gd               # pure state table
  context_scene_test.gd                # HUD dispatch and stale actions
  footprint_test.gd                    # rotation and multi-cell navigation/reach
docs/wood-design.md                    # gameplay decisions and exact controls
.github/workflows/web.yml              # import, all current tests, export and optional Pages publish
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
  scene prevents holding both. SUV footprint is reserved at (23,3) size 3×2;
  rear interaction cell is (25,4). Trunk UI is only accessible from reach.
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
godot --headless --script res://tests/map_test.gd
godot --headless --script res://tests/coffee_test.gd
godot --headless --script res://tests/seating_test.gd
godot --headless --script res://tests/responsive_test.gd
godot --headless --script res://tests/drag_test.gd
godot --headless --script res://tests/grinder_test.gd
godot --headless --script res://tests/grinder_input_test.gd
godot --headless --script res://tests/grinder_audio_test.gd
godot --headless --script res://tests/pour_test.gd
godot --headless --script res://tests/pour_input_test.gd
godot --headless --script res://tests/pour_audio_test.gd
godot --headless --script res://tests/campfire_audio_test.gd
godot --headless --script res://tests/action_context_test.gd
godot --headless --script res://tests/context_scene_test.gd
godot --headless --script res://tests/footprint_test.gd
```
All 18 automated suites passed on Godot 4.8 for v0.01b; rerun before every release. Test coverage:
projection, movement, tent/fire placement, light toggle, reachability,
chop, stump/nav update, duplicate prevention, carry/drop, split, fuel, and camper atlas
dimensions/direction/frame selection, SUV/gear ownership and placement, and map/road/shore connectivity.
Headless tests cannot verify appearance or browser/touch usability. Manually
play in Godot and test web/iPad. CI uses matching export templates.
Pages must be enabled. Web build now publishes tested pushes to main automatically; manual Web build with publish_pages=true is still available. PRs build without publishing. The game executable names include the commit prefix; version.json identifies the deployed commit.

## Known limitations / next steps
- SUV is parked only, no driving or travel system. Gear trunk has five reusable unique
  physical items, no arbitrary inventory slots or consumables yet. Brewing and sitting are prototypes.
- No persistence across restarts, full inventory, chopping block requirement,
  physics simulation or tree regrowth yet. A stump/log pile persists only for
  this session.
- Wood is rendered as simple pixel sprites. Chop/fall is a short scripted
  animation. The uncle has a dedicated idle/walk sprite sheet, but carry and
  axe poses are still overlays; bespoke carrying/chopping frames are future work.
- Tree canopy hit region is approximate, no full pixel hit-test.
- Need refine shoreline corners, add more decorative variety and more natural
  dirt transitions, and richer visual feedback. Some isolated forest pockets
  can be opened by chopping trees; no road/camp/trunk route requires chopping.
- Next refactor movement/navigation and equipment placement into independent
  modules when adding more objects. Consider explicit item IDs and save model,
  but do not add complex ECS or backend for a small prototype.
- Test browser/WebGL, touch on iPad and actual art appearance before claiming
  production ready. Prefer small PRs and keep this handover up to date.

## Coffee interaction prototype
- `trunk_view.gd` uses the approved muted pastel close-up and direct hotspots;
  unavailable gear is darkened and labelled OUT (not removed from baked art).
- `coffee_system.gd` owns beans, grind, kettle volume/heat, filter, bloom,
  poured volume, drainage and taste; no score or failure. A kettle can heat
  while grinding. Coffee is not a validated extraction simulation.
- `coffee_view.gd` is a four-object overlay; drag/circle gestures and buttons
  for water, heat and finish. Cup can be tapped when ready.
- `equipment_system.gd` owns the mounted coffee box; table cannot be packed
  until the box is removed. Cup uses a small carry overlay in the scene.
- Close-up art resources are original concept mockups cropped/resampled to
  320x200 game textures. Static art and English hints are first-pass; true
  independent sprites, more animation and audio need additional work.
- Test `tests/coffee_test.gd` checks prerequisites, parallel preparation,
  bloom, volume, drain, physical box transport, cup pickup and packing.
- Deployment is now automatic on tested pushes to main; manual Web build remains available.


## Seating and sipping
- Select a placed chair, R to sit from an adjacent walkable cell. Can hold a
  cup but not wood or equipment. The chair remains solid and cannot be packed
  while occupied. Actor navigation cell stays at the pre-seat approach tile;
  render camper and camera at the chair, not at a second occupied cell.
- R sips when seated with a cup, otherwise stands. Cup consumed once, 1.8 s
  raised mug overlay. Sitting is indefinite, no stats/reward. Movement,
  a different world click or Escape stands. Q packs only the vacant chair.
- Chair orientation is fixed southeast, with original camper upper-body
  atlas crop and bent-leg pixel art in `camper_art.gd`. This is a prototype
  pose rather than a bespoke animated seated sprite sheet.
- `seating_test.gd` covers no-chair rejection, occupancy/collision, cup sip,
  stand, moving away, and packing. Existing freeform coffee is unchanged.


## Responsive portrait / landscape
- Window stretch mode viewport, aspect expand. Use the window's current
  dimensions, not a device/user-agent check. On resize, the root content scale
  base switches to 390×720 portrait or 640×360 landscape. The visible logical
  viewport expands proportionally to fill the canvas; camera zoom is uniform
  2.7× portrait, 1× landscape. Authored map boundaries remain, so seeing outside
  the map is distinct from letterboxing.
- Scene owns resize orchestration; `responsive_layout.gd` computes shared art
  geometry and styling. HUD places status/action controls near the lower edge,
  light toggle at the top, and removes key legends from portrait buttons.
  All existing actions remain available via touch, including tent/fire/drop.
- Portrait trunk has direct art hotspots and larger accessible item buttons.
  Coffee retains touch/circle/drag and shows separate progress cards. Each
  close-up computes transformed hotspots from original art coordinates. Do
  not hardcode new coordinates in gesture handling or stretch art nonuniformly.
- Resizing cancels an in-progress gesture but keeps coffee and equipment state
  and the open modal. No duplicate native touch handler: mouse emulation
  remains on. Web export canvas resize policy remains adaptive (2).
- Regression test resizes 320×568, 390×844, 430×932, 768×1024, 568×320,
  844×390, 1024×768 and 1280×720. Checks aspect, control bounds, uniform zoom,
  remapped hotspots, grinder motion, viewport-dispatched taps and model
  preservation on rotation. Headless test is not a real iOS/Safari or Android
  touch test; visually verify in browser/device before claiming production-ready.


## Floating drag-to-walk controls
- `drag_move.gd` owns the screen-space gesture state, 14 logical pixel dead
  zone, eight screen-relative directions and 52 px visual radius.
  `drag_indicator.gd` is display-only and mouse-transparent, behind HUD panels.
- A world press begins in `_unhandled_input` so UI owns its own presses.
  Active gestures consume motion/release before GUI dispatch. Short taps select
  using the world coordinate captured at press time; crossing the dead zone
  clears the queued path/selection and remains a drag until release, even when
  returning to the center. Placement mode remains available after walking.
- Drag and WASD share the existing grid mover, collision/corner rules and
  equipment/wood carry speeds. Returning to center or releasing finishes the
  current grid step, without queuing another. Movement also stands from a chair.
- Single emulated touch/mouse pointer; no independent second-finger joystick.
  Focus loss, canceled touch, resize, Escape, chopping and modal entry cancel
  the gesture. A normal tap on HUD, trunk or coffee still belongs to that UI.
- `tests/drag_test.gd` checks quantization, threshold, knob radius, real viewport
  mouse event routing, continuous direction changes, stop/collision behavior,
  tap selection, HUD/modal ownership, focus cancellation and rotation. Run
  alongside existing tests. Real phone browser touch and feel still need manual QA.


## Grinder mini game
- Tap the tabletop grinder hotspot to open a dedicated full-screen top-down
  view, `grinder_view.gd`, layered inside `coffee_view.gd`. Back/Done or
  Escape returns to the tabletop; closing coffee hides both overlays.
- Original separate pixel sprites drawn by `grinder_art.gd`: wooden body, metal
  hopper, central shaft, rotating crank, knob, stable bean positions. Each
  scoop is represented by eight illustrative beans. The art projects
  `CoffeeSystem.remaining_beans_fraction()` into a diminishing bean count;
  recipe dose (`beans`) remains unchanged for taste/ratio.
- Hold the visible crank knob and drag in either direction within the active annulus. Angular
  movement drives the crank and existing model; three accumulated full turns
  finish the grind regardless of scoop count (prototype tuning). No timer,
  skill penalty, or physical extraction simulation. Reject center-crossing
  jumps, empty grinder, and movement without a valid press. Release, focus
  loss, canceled touch, or resizing stops the gesture without undoing progress.
- Same coffee model survives closing/reopening/rotation. New brewing model
  resets crank position. Heating continues while the grinder is open.
- `grinder_test.gd` uses viewport-dispatched mouse events to test opening,
  empty hopper, angle changes, depletion, reopen, rotate, completion and
  handoff to existing filter preparation. Responsive suite also exercises
  grinder geometry at eight screen sizes. Actual phone/browser feel and art
  appearance still require manual visual QA.


## Approved grinder polish — faded pastel pixel art and Foley
- Approved mockup: pale oatmeal timber, dusty rose-brown housing, cream rim,
  soft sage UI; nearest-neighbor chunky pixels. Original deterministic
  `tools/generate_grinder.py` authors six individual PNGs in
  `assets/sprites/coffee/grinder/`: body, bean atlas, crank, hub, knob, cloth.
  No text baked into art; `grinder_art.gd` layers around center pivot and
  renders the stable remaining-bean count. Knob orbit is 80% of art radius.
- Grinder hotspot has a real GUI button, and entering the full-screen
  mini game hides all tabletop controls. Closing restores them. No grinding
  action exists on tabletop. The actual knob must be held to begin a drag.
- `grinder_input.gd` is a pure signed-angle gesture, validates the knob
  hitbox, rejects center crossing/teleport and reanchors without credit.
  View handles pointer ownership, responsive layout, progress and routing.
- `grinder_audio.gd` is a separate movement-driven player: accepted angular
  deltas control pitch/volume; a 120ms inactivity timeout stops the loop.
  Release stops grinding; completion plays a short separate cue. Closing,
  resizing or focus loss silences both. Original nonmusical Foley assets are
  under `assets/audio/coffee/`; no soundtrack. Original Sound-generated Foley edited into a 1.74s loop and 0.50s completion cue, mono PCM16 at 24 kHz. Real browser audio listening/feel still needs QA.
- Web build publishes main after regression tests. Build writes version.json
  and uses a commit-prefixed .pck/.wasm/.js so mixed cached builds are avoided.
  Verify the live version.json before diagnosing a stale game, and test the
  live Pages site on actual mobile. A queued workflow is not a verified deploy.


## Approved top-down Pour-over mini game
- Existing tabletop preparation is unchanged: tap dripper for filter, rinse
  with hot water, load ground coffee; tap again to open Pour-over. A real GUI
  hotspot owns the tap; tabletop pouring and kettle drag are removed. The
  tabletop Pour-over button opens the same overlay. Back restores tools;
  Escape returns to tabletop, then closes coffee. The grinder is unchanged.
- `pour_view.gd` owns overlay, gesture routing, visual water level, phase
  labels and Finish/Take cup. `CoffeeSystem` is still sole authority for
  accepted water (24 ml/s), 30 ml bloom, four-second wait, 50 ml minimum finish,
  three-second drawdown, taste and finished cup. Only a held contact inside
  the bed pours; outside pauses, re-entry resumes; bloom/empty cancels the
  hold so a fresh press is required. Heat and brew timers advance even while
  the overlay is closed, and tapping Finish may end before capacity.
- `pour_input.gd` stores 24 visual wetness sectors (three concentric bands,
  eight clockwise sectors from +X), updated only with accepted ml. Wetness
  persists in this view across back/reopen/rotation, resets on a new model,
  and never affects game success. Angular speed is cosmetic/taste feedback;
  no forced pattern or score. Focus/input cancellation and layout reflow
  cancel pouring; no stale touch. `pour_art.gd` layers original 1x sprites,
  local wetness and shrinking bloom bubbles, water trail and kettle motion.
  Art source `tools/generate_pour.py` regenerates three sprites.
- `pour_audio.gd`: original Sound-generated nonmusical stream, drain and
  completion Foley in `assets/audio/coffee/pour_*.wav`, 24 kHz mono PCM16.
  Stream only on accepted pour and stops on release/outside/bloom; low drip
  during drawdown, completion cue once, close/focus/resize silence all.
- Tests `pour_test.gd`, `pour_input_test.gd`, `pour_audio_test.gd` plus
  responsive geometry regression. Browser/actual-mobile rendering, sound
  feel and touch ergonomics still require visual/manual QA.

## Campfire ambience
- `campfire_audio.gd` owns the loop only; `first_campsite.gd` supplies existing fire
  state and camper distance every frame, including during coffee/trunk overlays.
- Starts when a placed fire burns, fades to silence after dousing/burnout or
  at 10 grid tiles; full gain within 1.5 tiles. Seated distance uses chair tile.
  No change to the existing fuel timer or campfire gameplay. Original Sound
  Foley edited to 12.4s loop, mono PCM16 at 24 kHz, softly limited for rare pops.
- `campfire_audio_test.gd` covers loading/looping, silence at spawn, range,
  fade and extinguish. Actual listening on web/mobile remains manual QA.

## Release 0.01a — Coffee station, placement and HUD
- Release tracker [#1](https://github.com/sleepylemon/solo-camping/issues/1).
  Project `config/version` is authoritative; CI writes it with exact commit SHA in
  the web deployment `version.json`. Update CHANGELOG.md when shipping a new version.
- In world view, unpacked coffee tools have their own low-detail day/night
  sprite layers, aligned to the same two-cell table as its empty state.
  Packed coffee is a vintage brown canvas bag. Character carry uses directional
  hand anchors and walking-frame motion; the original camper atlas and other
  carried equipment are unchanged.
- Table anchors point to the first tile; the second is +X normally or +Y
  rotated. Model owns occupied cells and orientation, scene owns terrain and
  navigation validation, gear selection/packing/reach includes both cells.
  Placement mode previews a valid footprint and rotates with X or Rotate.
- Context resolver supplies up to two eligible action IDs. HUD renders only
  those actions; idle/approaching/chopping use compact status, and trunk/coffee
  overlays keep their own UI. Select the mounted table then Brew (no immediate
  automatic open) so Pack coffee remains accessible. Stand remains available
  while seated with a cup. Scene validates an action again at dispatch time.
- Camera zoom is uniform 2.7× portrait, 1× landscape. Real phone appearance,
  hand pose/readability, touch ergonomics and audio listening require manual QA.

## Release 0.01b — Foundation cleanup
- Keep the entry scene at `scenes/campsite/first_campsite.tscn`. Its script
  is now `scripts/world/first_campsite.gd`. The scene owns input and timing.
  Navigation owns map dictionaries and the AStar grid. Placement reads that
  grid, gear and wood for both preview and final validation.
- HUD and R/Q shortcuts use the same context resolver and scene recheck
  before dispatch. Extend the resolver and controller together. Exercise
  shortcuts in scene tests so selection and eligibility are covered.
- Register gear resources in `equipment_system.gd` under CATALOG in trunk
  order. Ground cells of 0 mean mounted, 1 means single tile and 2 means
  a rotatable pair. Keep item-specific art and trunk hotspots in their views.
  The catalog is shared. Session state belongs to the equipment instance.
- Campfire ticking stays paused during overlays. Audio tracks distance
  independently. Controls and asset paths are unchanged.
