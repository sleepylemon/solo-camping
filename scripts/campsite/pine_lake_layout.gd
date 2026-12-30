extends RefCounted
## Approved 30x30 layout. Rows are grid y, columns are grid x.
## . grass, ~ water, : campsite dirt, = access road, 1..3 pine variants,
## r rock, b bush (decorations only, no collision).
const SIZE := 30
const ROAD := Rect2i(23, 2, 7, 3)
const CAR_FOOTPRINT := Rect2i(23, 3, 3, 2)
const CAR_REAR := Vector2i(25, 4)
const CAR_CENTER := Vector2(24, 3.5)
const START := Vector2i(23, 5)
const CAMPSITE := Vector2i(8, 15)
const ROWS := [
	".3131b233.2.2.3.311.1.3.....32",
	"..21.11.312..1.2b...r3........",
	".323.22.1..1...1....2..=======",
	"33.....3.........3.31..=======",
	".............b23.13....=======",
	"~~.b.b......3...2..b..........",
	"~~~.3.........12.3....b.b....3",
	"~~~~....1..b1.....r..........1",
	"~~~~~...11b.......3.........b1",
	"~~~~~..r........r..b.1.......1",
	"~~~~~.........2....3.1.32....r",
	"~~~~~.::::........3.......3.3.",
	"~~~~~::::::r..........3....13.",
	"~~~~~:::::::..........222...r.",
	"~~~~~:::::::......3b.333r3.1..",
	"~~~~~:::::::...2r..1.b.2.3....",
	"~~~~~:::::::.......1.b3.......",
	"~~~~~:::::::.......3r.1...33.1",
	"~~~~~::::::r.....1....3..b....",
	"~~~~~::::::......b22..2.3.....",
	"~~~~...::..1......22......1b..",
	"~~~~123..r2.........1.13..b...",
	"~~~~.333.2.....1..3..31b.....2",
	"~~~2..3.21.1.2..b..3.....r3...",
	"~~~3............213....b3r..11",
	"~~..1...r..21.1.....b1....2...",
	"...rrb.....2.1..2.3r.........r",
	"222...........3...1.2..23....2",
	".....2...b.2..........3..r.1.2",
	"........13.32..1...2..13.12..1",
]

static func at(cell: Vector2i) -> String:
	return ROWS[cell.y][cell.x]

static func is_road(cell: Vector2i) -> bool:
	return ROAD.has_point(cell)

static func is_dirt(cell: Vector2i) -> bool:
	return at(cell) == ":" or is_road(cell)
