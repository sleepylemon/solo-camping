extends RefCounted
## 1 pixel = 1 logical viewport pixel. Sprite PNGs and procedural effects.
const PINES_DAY = [
	preload("res://assets/sprites/forest/pine_1_day.png"),
	preload("res://assets/sprites/forest/pine_2_day.png"),
	preload("res://assets/sprites/forest/pine_3_day.png"),
]
const PINES_NIGHT = [
	preload("res://assets/sprites/forest/pine_1_night.png"),
	preload("res://assets/sprites/forest/pine_2_night.png"),
	preload("res://assets/sprites/forest/pine_3_night.png"),
]
const TENT_DAY = preload("res://assets/sprites/camping/tent_day.png")
const TENT_NIGHT = preload("res://assets/sprites/camping/tent_night.png")
static func poly(canvas: Node2D, at: Vector2, points: Array, c: Color) -> void:
	var verts := PackedVector2Array()
	for point: Vector2 in points:
		verts.append(at + point)
	canvas.draw_colored_polygon(verts, c)

static func rect(c: Node2D, at: Vector2, x: int, y: int, w: int, h: int, color: String) -> void:
	c.draw_rect(Rect2(at + Vector2(x, y), Vector2(w, h)), Color(color))

static func ground(c: Node2D, p: Vector2, variant: int, water: bool, night: bool, dirt: bool) -> void:
	var grass := ["#344d43", "#3b5547", "#40594b", "#354e44"] if night else ["#789365", "#819c6d", "#8ca474", "#759060"]
	var earth := ["#626050", "#686453", "#706b59", "#625d4d"] if night else ["#aa9576", "#b5a282", "#b09e7e", "#a58d70"]
	var blue := ["#304958", "#334e5e", "#37505d", "#344b58"] if night else ["#608c91", "#67949a", "#729da0", "#648f94"]
	var colors := blue if water else (earth if dirt else grass)
	poly(c, p, [Vector2(-16,0),Vector2(0,-8),Vector2(16,0),Vector2(0,8)], Color(colors[variant]))
	if not water:
		var speck := "#546c55" if night else "#a0ae7c"
		if dirt:
			speck = "#84765d" if night else "#d1bc97"
		rect(c,p,-6+variant,1,2,1,speck)
		rect(c,p,5,-2+variant,1,1,speck)
		if not dirt and variant == 2:
			rect(c,p,7,2,1,2,speck)
			rect(c,p,6,1,1,1,speck)

static func outline_tile(c: Node2D, p: Vector2) -> void:
	c.draw_polyline(PackedVector2Array([p+Vector2(-15,0),p+Vector2(0,-7),p+Vector2(15,0),p+Vector2(0,7),p+Vector2(-15,0)]),Color("#edc68a"),1.0)

static func ripple(c: Node2D, p: Vector2, time: float, offset: int) -> void:
	var wave := int(time * 2.0 + offset) % 3
	rect(c,p,-5+wave,0,5,1,"#7898a0")
	rect(c,p,2+wave,3,3,1,"#4c7786")

static func tree(c: Node2D, p: Vector2, variant: int, night: bool) -> void:
	var texture: Texture2D = (PINES_NIGHT if night else PINES_DAY)[clampi(variant, 0, 2)]
	c.draw_texture(texture, p - Vector2(20, 58))

static func tent(c: Node2D, p: Vector2, night: bool) -> void:
	c.draw_texture(TENT_NIGHT if night else TENT_DAY, p - Vector2(22, 35))

static func glow(c: Node2D, p: Vector2, night: bool) -> void:
	if night:
		for i in 4:
			var r := 12 + 8 * i
			poly(c,p,[Vector2(-r,0),Vector2(0,-r*0.5),Vector2(r,0),Vector2(0,r*0.5)],Color(0.94,0.55,0.19,0.06))

static func fire(c: Node2D, p: Vector2, lit: bool, time: float) -> void:
	for v: Vector2 in [Vector2(-5,0),Vector2(-2,-3),Vector2(3,-3),Vector2(6,0),Vector2(2,3),Vector2(-3,3)]:
		rect(c,p+v,-2,-1,4,3,"#81766a")
	rect(c,p,-4,-1,8,2,"#674736")
	rect(c,p,-1,-3,2,6,"#97654a")
	if lit:
		var h := 1 + int(time*8.0)%3
		rect(c,p,-4,-6,8,6,"#d75e39")
		rect(c,p,-3,-9-h,6,9+h,"#f49b43")
		rect(c,p,-1,-12-h,3,11+h,"#ffe1a6")
		rect(c,p,-1,-6,4,5,"#fff1bd")
		for i in 3:
			var t := fposmod(time*10.0 + i*7.0,22.0)
			rect(c,p,int(sin(t*0.25+i)*5.0),-10-int(t),1,1,"#edbc74")

static func camper(c: Node2D, p: Vector2, side: int, moving: bool, time: float) -> void:
	var bob := int(time*9.0)%2 if moving else 0
	poly(c,p,[Vector2(-7,1),Vector2(0,-3),Vector2(7,1),Vector2(0,5)],Color("#192927aa"))
	rect(c,p,-5,-3-bob,4,5,"#383c3b")
	rect(c,p,1,-3+bob,4,5,"#383c3b")
	rect(c,p,-6,-13-bob,12,11,"#627d69")
	rect(c,p,-7*side if side == 1 else 3,-12-bob,5,8,"#ac7850")
	rect(c,p,-5,-24-bob,10,12,"#c99369")
	rect(c,p,-4,-23-bob,8,9,"#efc6a0")
	rect(c,p,-6,-25-bob,12,4,"#494b3e")
	rect(c,p,-7,-22-bob,14,2,"#777c5c")
	rect(c,p,2*side,-19-bob,1,2,"#383d3a")
	rect(c,p,side*5,-10-bob,2,5,"#d4ab80")
	rect(c,p,-4,-15-bob,8,2,"#e4b96c")
