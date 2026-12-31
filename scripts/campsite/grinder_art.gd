extends RefCounted
## Original 1x pixel sprites in a 64x64 art space, nearest-neighbor scaled.
## Pure presentation: recipe dose and grinding progress live in CoffeeSystem.
const BEANS_PER_SCOOP := 8
const KNOB_ORBIT := 0.80
const BODY = preload("res://assets/sprites/coffee/grinder/body.png")
const BEANS = preload("res://assets/sprites/coffee/grinder/beans.png")
const CRANK = preload("res://assets/sprites/coffee/grinder/crank.png")
const HUB = preload("res://assets/sprites/coffee/grinder/hub.png")
const KNOB = preload("res://assets/sprites/coffee/grinder/knob.png")
const CLOTH = preload("res://assets/sprites/coffee/grinder/cloth.png")

static func bean_count(scoops: int, remaining: float) -> int:
	return ceili(scoops * BEANS_PER_SCOOP * clampf(remaining,0,1))

static func _bean(c: CanvasItem, p: Vector2, variant: int, side: float) -> void:
	c.draw_texture_rect_region(BEANS,Rect2(p-Vector2.ONE*side*0.5,Vector2.ONE*side),
		Rect2((variant%4)*12,0,12,12))

static func draw_table(c: CanvasItem, view_size: Vector2) -> void:
	# Wide pale-oat wooden planks with sparse stepped grain, rather than a
	# noisy repeating texture. Decoration stays in screen space.
	c.draw_rect(Rect2(Vector2.ZERO,view_size),Color("#f3dfc8"))
	var px := maxf(1.0,roundf(minf(view_size.x,view_size.y)/96.0))
	var plank := px*25.0
	var y := px*16.0
	var row := 0
	while y < view_size.y:
		c.draw_rect(Rect2(0,y,view_size.x,px*2),Color("#dabda6"))
		c.draw_rect(Rect2(0,y+px*2,view_size.x,px),Color("#f9e8d2"))
		var x := px*(5.0 if row%2==0 else 21.0)
		c.draw_rect(Rect2(x,y+px*6,px*7,px),Color("#e5c9b2"))
		x = view_size.x-px*15
		c.draw_rect(Rect2(x,y+px*14,px*5,px),Color("#e5cab3"))
		y += plank
		row += 1
	var cloth_side := px*30.0
	c.draw_texture_rect(CLOTH,Rect2(Vector2(view_size.x-cloth_side,0),Vector2.ONE*cloth_side),false)
	# Two decorative beans near the lower left; they are not recipe inventory.
	if view_size.y > view_size.x:
		var p := Vector2(px*8,view_size.y-px*41)
		_bean(c,p,1,px*8)
		_bean(c,p+Vector2(px*7,px*6),3,px*8)

static func draw(c: CanvasItem, center: Vector2, radius: float, scoops: int, remaining: float, crank_angle: float) -> void:
	# Layer 1 — body, metal lip and empty hopper. Transparent corners.
	c.draw_texture_rect(BODY,Rect2(center-Vector2.ONE*radius,Vector2.ONE*radius*2.0),false)
	var unit := radius/32.0

	# Layer 2 — stable spiral arrangement. Use smaller illustrative beans
	# for larger doses. Rendering only consumes the fraction, never the dose.
	var total := scoops*BEANS_PER_SCOOP
	var count := bean_count(scoops,remaining)
	var bean_side := clampf(12.0-1.5*scoops,6.0,10.0)*unit
	for i in count:
		var idx := (i*13)%maxi(total,1)
		var theta := idx*2.39996323
		var distance := 7.5+6.0*sqrt((idx+0.5)/maxf(total,1.0))
		var p := center+(Vector2.from_angle(theta)*distance).round()*unit
		_bean(c,p,idx,bean_side)

	# Layer 3 — a rotating metal arm on its true center pivot. The knob
	# stays upright so it remains a large clear finger target from any angle.
	c.draw_set_transform(center,crank_angle,Vector2.ONE*unit)
	c.draw_texture_rect(CRANK,Rect2(-4,-4.5,32,9),false)
	c.draw_set_transform(Vector2.ZERO)
	c.draw_texture_rect(HUB,Rect2(center-Vector2.ONE*8.0*unit,Vector2.ONE*16.0*unit),false)
	var tip := center+Vector2.from_angle(crank_angle)*(radius*KNOB_ORBIT)
	c.draw_texture_rect(KNOB,Rect2(tip-Vector2.ONE*7.0*unit,Vector2.ONE*14.0*unit),false)
