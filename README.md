# Solo Camping

A cozy, atmospheric isometric pixel-art game about spending quiet time in nature.

**Current release: 0.01a** · [Changelog](CHANGELOG.md)

## Milestone 02 — A Day in the Woods

Arrive at Pine Lake in the morning with a parked SUV. Unpack your camping gear, pitch your tent, gather wood, carry it back to camp,
split it into firewood and feed the fire. No hunger timers, enemies or game over.
The terrain, pine trees, tent, wood and cute uncle camper use original pixel-art PNG atlases/sprites.
See the [uncle camper preview](docs/uncle-camper-preview.png).

### Run locally

1. Install Godot 4.8 (standard, not .NET).
2. Clone this repository and import `project.godot` in Godot.
3. Press F5 to play.

| Control | Action |
|---|---|
| WASD / arrows | Move |
| Mouse click / tap | Walk or select an object and approach |
| Hold and drag on the map | Walk in the drag direction; release to stop |
| R / primary action | Trunk, gear, wood/fire, coffee, sit/sip/stand |
| Q / secondary action | e.g. split a log, pack equipment or stand |
| G / Drop | Put carried wood on the current tile |
| X / Rotate | Rotate the two-cell table while placing it |
| E / Tent | Choose nearby tile to place tent, or pack |
| F / Fire | Place a campfire, then toggle light/douse |
| T | Switch morning/night palette |
| Escape | Cancel selection / placement / queued walk |

### Play on mobile or tablet

The viewport fills the available browser canvas and adjusts to portrait or
landscape automatically. Portrait uses 2.7× zoom; landscape stays at 1×. The bottom HUD shows zero to two available context actions only. Press and drag
anywhere on the playable map to walk with a floating joystick (eight directions).
Return to the center or release to stop after the current step. A short tap
still walks to a tile or selects equipment; use the contextual lower buttons. The trunk
has a touch-friendly item list alongside the picture, and the coffee view
retains its drag/circle gestures with readable progress cards. Rotating
preserves the game and coffee progress. Actual browser chrome/safe areas vary
by device; real iOS/Android device verification remains recommended.

### Pine Lake layout

The 30×30 map has a lakeshore on the left, spacious forest and a clearing
for camping. A short dirt road enters at the upper-right and ends at the
parked SUV. The camper starts next to the vehicle; walk to the lakeshore
after unpacking. Layout data lives in `scripts/campsite/pine_lake_layout.gd`.

### Arrive and set up camp

Click the parked SUV and wait until the camper reaches its rear. Press R (Trunk)
to open it and choose a tent, fire kit, table, chair, or coffee box by tapping the object in the close-up. Carry one equipment item
at a time. Walk to the desired location, press R (Place), then tap an empty
nearby tile. The table uses two adjacent grid cells; X or Rotate changes its orientation before tapping a valid anchor. Select either cell of the placed table. Select a placed tent/table and choose Pack; choose Pack on a vacant chair. Return to the
trunk and use Return held gear. Douse the fire with F before packing it with Q.
Gear cannot be placed until unpacked from the SUV.

### Coffee prototype
Place the camp table first, then carry the coffee box from the SUV and select
the table, R or Set coffee to mount it. The packed brown canvas bag becomes four arranged coffee tools. Select the table when within reach, then choose Brew (R) to open the four-tool
close-up; close it to return to camp. Tap the tin to add scoops,
fill the kettle in 100 ml increments and heat it. Tap the grinder to open its
top-down mini game; hold the visible knob and rotate the handle in either direction. Visible
beans gradually disappear over three full turns; return to the tabletop when
ready. Closing or rotating the view preserves progress. Grinding Foley plays
only with accepted motion; faster turns raise the speed and volume gently.
Tap the dripper to prepare, rinse and load the filter when ready. Tap again
to open the top-down Pour-over mini game. Hold on the coffee bed and drag in
circles: the gooseneck spout follows the contact point, wet patches bloom, and
water only pours within the bed. Release or leave the bed to stop. The first
30 ml pauses for a four-second bloom; hold again afterward. Finish the pour
(from 50 ml), wait three seconds for drawdown, and select Take cup to carry it.
The view uses original water/drip Foley synced to accepted pouring and draining. R on empty ground sips. Close the view and Q on the
selected table to pack the box. No score, time limit or failure. Timing and
ratio are simplified for interaction testing, not a real coffee recipe.
The tabletop close-up is a static prototype with mapped hotspots; the
grinder and pour-over each have their own layered pixel sprites and gestures.

### Rest by the lake
Unpack and place a chair. Select it, approach, and press R to sit with empty
hands or a coffee cup. R sips if holding a cup; otherwise it stands. Click
another location, move with WASD, or Escape to stand. Select a vacant chair and
Q to pack it. The seated sprite reuses the original uncle and chair palette.

Click a tree and wait until the camper arrives, press R to chop, then R to pick
up the log. Walk back to camp and G to drop it. Press Q three times to turn
one large log into four small firewood pieces, then R to pick them up.
Select your campfire and press R to add one small piece (30 seconds of fuel).
A new fire starts with 30 seconds of fuel. The fire can go out without penalties.

The first Copilot survival prototype remains in `main.tscn` and the top-level
legacy scripts. The active scene is `scenes/campsite/first_campsite.tscn`.

For architecture, decisions, test paths and next steps, start at [HANDOVER.md](HANDOVER.md).

## Test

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
```

## Web export

Install matching Godot export templates via Editor > Manage Export Templates,
then export using the Web preset. Or:

```sh
mkdir -p build/web
godot --headless --export-release Web build/web/index.html
```

Serve the entire build/web folder over HTTP(S); do not open index.html directly.
The Web preset uses Compatibility rendering and single-threaded WebAssembly.

The Web build workflow runs on pushes and PRs. Download its web artifact from Actions.
With Settings > Pages > GitHub Actions enabled, tested main pushes now publish
automatically. Manual Web build on main with publish_pages checked is also
supported. The deployed version.json identifies the commit, and the executable
assets are versioned to avoid reusing a previous game cache. No repository
visibility is changed by this project.

## Design

See [game-design.md](docs/game-design.md) and the [asset catalogue](assets/README.md). Art, controls and lighting are proof-of-concept. Carried wood and piles persist for the current session only. No disk save or weather yet. The grinder has motion-driven sound effects.
