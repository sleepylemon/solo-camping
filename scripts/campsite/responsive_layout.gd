extends RefCounted
## Shared responsive geometry and palette; never changes gameplay state.
const LANDSCAPE := Vector2i(640,360)
const PORTRAIT := Vector2i(390,720)
const ART_RATIO := 1.6
const TEXT := Color("#efe5cb")
const MUTED := Color("#b9c6ad")
const GOLD := Color("#e8c18c")

static func portrait(window_size: Vector2i) -> bool:
	return window_size.y > window_size.x

static func base_size(tall: bool) -> Vector2i:
	return PORTRAIT if tall else LANDSCAPE

static func landscape_origin(view: Vector2) -> Vector2:
	return ((view - Vector2(LANDSCAPE)) * 0.5).round()

static func portrait_art(view: Vector2) -> Rect2:
	var height_share := 0.26 if view.y <= 740 and view.x <= 450 else 0.31
	var w := minf(view.x-36.0,view.y*height_share*ART_RATIO)
	var h := w/ART_RATIO
	return Rect2(Vector2((view.x-w)*0.5,82).round(),Vector2(w,h).round())

## Map the reference art hotspots, not the screen itself, into the resized panel.
static func map_rect(r: Rect2, original: Rect2, displayed: Rect2) -> Rect2:
	var scale := displayed.size / original.size
	return Rect2(displayed.position + (r.position-original.position)*scale,r.size*scale)

static func panel(color: Color = Color("#23372ded"), border: Color = Color("#60735b"), radius: int = 9) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	return s

static func style_button(b: Button, primary: bool = false) -> void:
	var bg := Color("#c6a676") if primary else Color("#304639")
	var ink := Color("#26322b") if primary else TEXT
	b.add_theme_stylebox_override("normal",panel(bg,Color("#dbc49a") if primary else Color("#536957"),8))
	b.add_theme_stylebox_override("hover",panel(bg.lightened(0.12)))
	b.add_theme_stylebox_override("pressed",panel(bg.darkened(0.10)))
	b.add_theme_stylebox_override("disabled",panel(Color("#293a32"),Color("#46594e")))
	b.add_theme_color_override("font_color",ink)
	b.add_theme_color_override("font_hover_color",ink)
	b.add_theme_color_override("font_pressed_color",ink)
	b.add_theme_color_override("font_disabled_color",Color("#899a85"))
	b.focus_mode = Control.FOCUS_NONE
