extends RefCounted
## Execute the specific action chosen by keyboard or HUD after revalidation.
const Coffee = preload("res://scripts/coffee/coffee_system.gd")
const Wood = preload("res://scripts/wood/wood_system.gd")

static func dispatch(scene: Node2D, id: String) -> void:
	if id in ["chop", "pick", "trunk", "set_coffee", "feed", "brew", "sit"]:
		scene._face_toward(scene.selected)
	match id:
		"trunk":
			scene.trunk_open = true
			scene.message = "Choose gear to unpack from the SUV."
		"chop":
			scene.chop_target = scene.selected
			scene.chopping = scene.CHOP_DURATION
			scene.message = "Chopping pine..."
		"pick":
			if scene.wood.pick_up(scene.selected) > 0:
				scene.message = "Carrying %s." % scene.wood.carry_description()
		"split":
			var tier: int = scene.wood.split(scene.selected)
			if tier > 0:
				scene.message = "Split into two %s pieces." % Wood.LABEL[tier]
		"feed":
			if scene.wood.consume_firewood():
				scene.fire.feed()
				scene.message = "Added firewood. Stay warm."
		"set_coffee":
			if scene.gear.mount_coffee():
				scene.message = "Coffee bag on the table. Tap the table to brew."
		"pack_coffee":
			if scene.gear.pack_coffee():
				scene.coffee = Coffee.new()
				scene.coffee_view.model = scene.coffee
				scene.selected = scene.NONE
				scene.message = "Coffee bag packed. Return it to the SUV."
		"brew": scene._open_coffee()
		"sit": scene._sit()
		"stand": scene._stand()
		"sip": scene._sip()
		"drop": scene._drop_wood()
		"place", "cancel": scene._begin_placement(scene.gear.held)
		"rotate": scene._rotate_placement()
		"pack": scene._pack_gear(scene.gear.item_at(scene.selected))
		"light", "douse": scene._toggle_fire()
