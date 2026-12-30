# Solo Camping

A cozy, atmospheric isometric pixel-art game about spending quiet time in nature.

## First Campsite — milestone 01

Explore Pine Lake, choose a campsite, pitch your tent and light a fire. No timer,
survival pressure, enemies or game over. Original pine and tent PNG sprites; other visuals are still procedural.

### Run locally

1. Install Godot 4.8 (standard, not .NET).
2. Clone this repository and import `project.godot` in Godot.
3. Press F6 on `scenes/campsite/first_campsite.tscn` or F5 to play.

| Control | Action |
|---|---|
| WASD / arrows | Move |
| Mouse click / tap | Walk to a tile |
| E / Tent button | Select tent placement, then click nearby ground; pack after placement |
| F / Fire button | Place fire on nearby ground, then toggle light/douse |
| T / Morning or Night button | Switch time palette |
| Escape | Cancel placement |

The initial Copilot-authored survival prototype remains in `main.tscn` and
`scripts/` for reference; the new main scene is `scenes/campsite/first_campsite.tscn`.

## Test

```sh
godot --headless --editor --import --quit
godot --headless --script res://tests/smoke_test.gd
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
To publish, enable Settings > Pages > GitHub Actions (your plan and repository
visibility must support Pages), then run the Web build workflow on main with
publish_pages checked. No repository visibility is changed by this project.

## Design

See [game-design.md](docs/game-design.md) and the [asset catalogue](assets/README.md). For now, art, controls, and lighting
are proof-of-concept. There is no persistent save, weather, sound, or inventory yet.
