extends RefCounted
## Original top-down pixel-art grinder, in a 128x128 logical art space.
## Model progress controls visible beans; no gameplay state is owned here.
const BEANS_PER_SCOOP := 8
const C := Vector2(64,64)

static func bean_count(scoops: int, remaining: float) -> int:
	return ceili(scoops * BEANS_PER_SCOOP * clampf(remaining,0,1))

static func _disc(c: CanvasItem, center: Vector2, radius: float, color: String) -> void:
	# Low-resolution stepped outline, deliberately without antialiasing.
	for y in range(-int(radius),int(radius)+1,2):
		var half := floorf(sqrt(maxf(0.0,radius*radius-y*y))/2.0)*2.0
		c.draw_rect(Rect2(center+Vector2(-half,y),Vector2(half*2+2,2)),Color(color))

static func _bean(c: CanvasItem, p: Vector2, variant: int) -> void:
	var brown := ["#78452d","#945637","#a9663e"][variant%3] as String
	c.draw_rect(Rect2(p+Vector2(-3,-4),Vector2(6,8)),Color("#39291e"))
	c.draw_rect(Rect2(p+Vector2(-4,-2),Vector2(8,4)),Color("#39291e"))
	c.draw_rect(Rect2(p+Vector2(-2,-3),Vector2(4,6)),Color(brown))
	c.draw_rect(Rect2(p+Vector2(-3,-2),Vector2(6,3)),Color(brown))
	c.draw_rect(Rect2(p+Vector2(-2,-2),Vector2(2,2)),Color("#d18a53"))
	c.draw_rect(Rect2(p+Vector2(0,-2),Vector2(1,3)),Color("#513222"))
	c.draw_rect(Rect2(p+Vector2(1,1),Vector2(1,2)),Color("#513222"))

static func draw(c: CanvasItem, center: Vector2, radius: float, scoops: int, remaining: float, crank_angle: float) -> void:
	c.draw_set_transform(center-Vector2.ONE*radius,0,Vector2.ONE*(radius/64.0))
	# Warm wood case, brushed metal rim and recessed open hopper.
	_disc(c,C+Vector2(3,5),60,"#19261e")
	_disc(c,C,60,"#433827")
	_disc(c,C,57,"#bd8b54")
	_disc(c,C,54,"#9d6d43")
	for i in range(5):
		var y := 22+i*20
		for x in [15,104]:
			c.draw_rect(Rect2(x,y,8,2),Color("#d8a668"))
	_disc(c,C,48,"#483e32")
	_disc(c,C,46,"#c2c0a5")
	_disc(c,C,43,"#777b6d")
	_disc(c,C,39,"#514b3d")
	_disc(c,C,35,"#655a45")
	# Fixed seed-like spiral: bean locations stay stable as beans disappear.
	var total := scoops*BEANS_PER_SCOOP
	var count := bean_count(scoops,remaining)
	for i in count:
		var idx := (i*13)%maxi(total,1)
		var theta := idx*2.39996323
		var distance := 7.0+26.0*sqrt((idx+0.5)/maxf(total,1.0))
		_bean(c,(C+Vector2.from_angle(theta)*distance).round(),idx)
	# Central burr/shaft, crank arm and wooden knob follow angular input.
	_disc(c,C,11,"#393d34")
	_disc(c,C,8,"#a8ad97")
	_disc(c,C,5,"#ddd6b6")
	var tip := (C+Vector2.from_angle(crank_angle)*51.0).round()
	c.draw_line(C+Vector2(2,3),tip+Vector2(2,3),Color("#272e28"),9)
	c.draw_line(C,tip,Color("#575f55"),8)
	c.draw_line(C-Vector2(1,1),tip-Vector2(1,1),Color("#aeb6a0"),4)
	_disc(c,tip+Vector2(1,2),10,"#3e3124")
	_disc(c,tip,9,"#91603d")
	_disc(c,tip,6,"#c8935a")
	c.draw_rect(Rect2(tip-Vector2(4,4),Vector2(5,2)),Color("#efd09a"))
	c.draw_set_transform(Vector2.ZERO)
