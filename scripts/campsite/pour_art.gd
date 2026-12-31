extends RefCounted
## Pure presentation for the dedicated top-down pour-over scene.
## Original 1x nearest-neighbor sprites + dynamic bed wetness and stream.
const DRIPPER = preload("res://assets/sprites/coffee/pour/dripper.png")
const KETTLE = preload("res://assets/sprites/coffee/pour/kettle.png")
const GRAIN = preload("res://assets/sprites/coffee/pour/grounds_grain.png")
const BED_FRACTION := 0.58
const KETTLE_ORBIT := 0.81
const SECTORS := 8
const RADIAL_BANDS := 3
const DRY := Color("#a77b61")
const WET := Color("#785345")
const BUBBLE_EDGE := Color("#a77e61")
const BUBBLE_LIGHT := Color("#ead1af")
const SAGE_INK := Color("#737d68")
const SAGE_DARK := Color("#93a087")
const SAGE_LIGHT := Color("#dce0c4")
const WATER_DARK := Color("#8eaaa2")
const WATER_HI := Color("#dbece0")

static func _wet(wetness: PackedFloat32Array,index: int) -> float:
	return clampf(wetness[index],0.0,1.0) if index < wetness.size() else 0.0

static func _pixel_point(center: Vector2, angle: float, r: float, unit: float) -> Vector2:
	var p := Vector2.from_angle(angle)*r
	var snapped := (p/unit).round()*unit
	return center+snapped.limit_length(r)

static func _sector(c: CanvasItem,center: Vector2,radius: float,unit: float,band: int,sector: int,tone: Color) -> void:
	# The radial indexing is the same as pour_input.gd: band*8 + sector.
	# Segmented arcs form the chunky silhouette without visible separators.
	var a := sector*TAU/SECTORS
	var outer := radius*(band+1)/RADIAL_BANDS
	var inner := radius*band/RADIAL_BANDS
	var step := TAU/SECTORS/5.0
	var polygon := PackedVector2Array()
	for k in range(6):
		polygon.append(_pixel_point(center,a+k*step,outer,unit))
	if inner > 0.0:
		for k in range(5,-1,-1):
			polygon.append(_pixel_point(center,a+k*step,inner,unit))
	else:
		polygon.append(center)
	c.draw_colored_polygon(polygon,tone)

static func _bed(c: CanvasItem,center: Vector2,radius: float,wetness: PackedFloat32Array,water_level: float,bloom: float) -> void:
	var unit := radius/BED_FRACTION/32.0
	# 24 wedge fills directly visualize the real input model. No baked
	# circular progress meter, so wet and dry spots are visibly distinct.
	for band in RADIAL_BANDS:
		for sector in SECTORS:
			var wet := _wet(wetness,band*SECTORS+sector)
			var tone := DRY.lerp(WET,roundf(wet*7.0)/7.0)
			# Standing surface water adds a restrained sheen in wetted cells.
			tone = tone.lerp(Color("#967362"),clampf(water_level,0.0,1.0)*wet*0.33)
			_sector(c,center,radius,unit,band,sector,tone)
	c.draw_texture_rect(GRAIN,Rect2(center-Vector2.ONE*radius,Vector2.ONE*radius*2.0),false)
	# Surface-water glints visibly recede while the water drains. They
	# belong to the bed, never the kettle's reservoir.
	var level := clampf(water_level,0.0,1.0)
	for i in range(12):
		var cell := (i*7+5)%24
		if _wet(wetness,cell) < 0.12 or level < (i+1.0)/13.0:
			continue
		var ring := cell/SECTORS as int
		var sector := cell%SECTORS
		var angle := (sector+0.5)*TAU/SECTORS
		var distance := (ring+0.54)*radius/RADIAL_BANDS
		var p := (center+Vector2.from_angle(angle)*distance).snapped(Vector2.ONE*unit)
		c.draw_rect(Rect2(p,Vector2(unit*2.0,unit)),Color("#d4bda1"))
		if level > 0.60:
			c.draw_rect(Rect2(p+Vector2(unit*2.0,unit),Vector2.ONE*unit),Color("#c1a287"))
	if bloom <= 0.0:
		return
	# A few chunky bloom bubbles only in wetted cells. They visibly shrink
	# during the pause and disappear when bloom countdown reaches zero.
	var fraction := clampf(bloom/4.0,0.0,1.0)
	for i in range(14):
		var cell := (i*7+3)%24
		if _wet(wetness,cell) < 0.12:
			continue
		var ring := cell/SECTORS as int
		var sector := cell%SECTORS
		var angle := (sector+0.5)*TAU/SECTORS
		var distance := (ring+0.5)*radius/RADIAL_BANDS
		var p := (center+Vector2.from_angle(angle)*distance).snapped(Vector2.ONE*unit)
		if fraction < float(i%5)*0.14:
			continue
		var side := unit*(3.0 if fraction > 0.45 and i%3==0 else 2.0)
		c.draw_rect(Rect2(p-Vector2.ONE*side*0.5,Vector2.ONE*side),BUBBLE_EDGE)
		c.draw_rect(Rect2(p-Vector2.ONE*side*0.35,Vector2.ONE*unit),BUBBLE_LIGHT)

static func _stair_stroke(c: CanvasItem,points: PackedVector2Array,unit: float,width: float,tone: Color) -> void:
	# Pixel grid sampling keeps the dynamic gooseneck and water trail hard
	# edged rather than drawing high-resolution anti-aliased vector lines.
	for i in range(points.size()-1):
		var a := points[i]
		var b := points[i+1]
		var steps := maxi(1,ceili(a.distance_to(b)/unit))
		for j in range(steps+1):
			var p := a.lerp(b,float(j)/steps).snapped(Vector2.ONE*unit)
			c.draw_rect(Rect2(p-Vector2.ONE*width*0.5,Vector2.ONE*width),tone)

static func _kettle(c: CanvasItem,center: Vector2,radius: float,target: Vector2,pouring: bool) -> void:
	var bed := radius*BED_FRACTION
	var offset := (target-center).limit_length(bed)
	# At rest the kettle sits upper right. When pouring it tracks outward
	# from the finger so the body stays clear of most of the grounds.
	var direction := Vector2(1.0,-1.0).normalized()
	if pouring and offset.length() > radius*0.10:
		direction = offset.normalized()
	var body := center+direction*radius*KETTLE_ORBIT
	var side := direction.orthogonal()
	var pixel := radius/48.0
	var aim := center+offset if pouring else center+direction*radius*0.38
	var tip := aim+direction*radius*0.09 if pouring else aim
	# The narrow, looping neck points toward the actual gameplay target.
	var start := body-direction*radius*0.13
	var curve := PackedVector2Array([
		start,
		start-direction*radius*0.09+side*radius*0.08,
		tip+direction*radius*0.08+side*radius*0.04,
		tip
	])
	_stair_stroke(c,curve,pixel,pixel*3.0,SAGE_INK)
	_stair_stroke(c,curve,pixel,pixel*2.0,SAGE_DARK)
	_stair_stroke(c,curve,pixel,pixel,SAGE_LIGHT)

	if pouring:
		var stream := PackedVector2Array([tip,tip.lerp(aim,0.5),aim])
		_stair_stroke(c,stream,pixel,pixel*2.0,WATER_DARK)
		_stair_stroke(c,stream,pixel,pixel,WATER_HI)
		# Tiny landing splash becomes the focus of user feedback, without
		# covering the sector colors or drawing any persistent HUD effects.
		var impact := aim.snapped(Vector2.ONE*pixel)
		c.draw_rect(Rect2(impact-Vector2.ONE*pixel,Vector2.ONE*pixel*2.0),WATER_HI)
		for i in range(3):
			var p := (impact+Vector2.from_angle(float(i)*TAU/3.0+direction.angle())*pixel*2.0).snapped(Vector2.ONE*pixel)
			c.draw_rect(Rect2(p,Vector2.ONE*pixel),WATER_DARK)

	# Kettle sprite +X is the rear handle; its left edge joins the gooseneck.
	# Body scale includes handle clearance. At orbit 0.81r all opaque pixels
	# remain beneath the requested maximum total radius 1.10r.
	var scale := radius/54.0
	c.draw_set_transform(body,direction.angle(),Vector2.ONE*scale)
	c.draw_texture_rect(KETTLE,Rect2(-11,-10,24,20),false)
	c.draw_set_transform(Vector2.ZERO)

static func draw(c: CanvasItem,center: Vector2,radius: float,target: Vector2,wetness: PackedFloat32Array,water_level: float,bloom: float,pouring: bool,has_grounds: bool) -> void:
	if radius <= 0.0:
		return
	c.draw_texture_rect(DRIPPER,Rect2(center-Vector2.ONE*radius,Vector2.ONE*radius*2.0),false)
	if has_grounds:
		_bed(c,center,radius*BED_FRACTION,wetness,water_level,bloom)
	_kettle(c,center,radius,target,pouring)
