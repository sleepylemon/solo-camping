extends RefCounted
## Pure action eligibility rules. Scene supplies current state and rechecks
## these same IDs on dispatch. The HUD only renders eligible actions.
const WoodSystem = preload("res://scripts/wood/wood_system.gd")
const Equipment = preload("res://scripts/equipment/equipment_system.gd")
const LABELS := {
	"chop":"Chop","pick":"Pick up","split":"Split","drop":"Drop",
	"trunk":"Open trunk","place":"Place","cancel":"Cancel","rotate":"Rotate",
	"set_coffee":"Set coffee","pack":"Pack","brew":"Brew","pack_coffee":"Pack coffee",
	"sit":"Sit","stand":"Stand","sip":"Sip","feed":"Add firewood","light":"Light","douse":"Douse"
}

static func resolve(s: Dictionary) -> Array[Dictionary]:
	var actions: Array[Dictionary] = []
	if s.get("busy",false) or s.get("moving",false) or s.get("overlay",false) or not s.get("settled",false):
		return actions

	var cup: bool = s.get("cup",false)
	var held: String = s.get("held","")
	var wood_count: int = s.get("wood_count",0)
	var hands_free := held == "" and wood_count == 0 and not cup
	if s.get("seated",false):
		if cup:
			_add(actions,"sip")
		_add(actions,"stand")
		return actions

	var placement: Variant = s.get("placement","")
	var placing: bool = (placement is bool and placement) or (placement is String and not placement.is_empty())
	var can_place := Equipment.can_place(held) and wood_count == 0 and not cup
	if placing and can_place:
		if placement is String and Equipment.can_rotate(placement):
			_add(actions,"rotate")
		_add(actions,"cancel")
		return actions

	var target: String = s.get("target","")
	if s.get("near",false):
		match target:
			"tree":
				if hands_free:
					_add(actions,"chop")
			"wood":
				if held == "" and not cup and s.get("can_pick",false):
					_add(actions,"pick")
				if hands_free and s.get("can_split",false):
					_add(actions,"split")
			"suv":
				# Free hands can collect gear; held gear may be returned.
				if hands_free or held != "":
					_add(actions,"trunk")
			"fire":
				var lit: bool = s.get("fire_lit",false)
				if wood_count>0 and s.get("wood_tier",0)==WoodSystem.Tier.SMALL:
					_add(actions,"feed")
				if lit:
					_add(actions,"douse")
				else:
					if s.get("fire_fuel",0.0)>0.0:
						_add(actions,"light")
					if hands_free:
						_add(actions,"pack")
			"chair":
				if held == "" and wood_count == 0:
					_add(actions,"sit")
				if hands_free:
					_add(actions,"pack")
			"table":
				if s.get("coffee_on",false):
					if hands_free:
						_add(actions,"brew")
						_add(actions,"pack_coffee")
				elif held == "coffee" and wood_count == 0 and not cup:
					_add(actions,"set_coffee")
				elif hands_free:
					_add(actions,"pack")
			"tent":
				if hands_free:
					_add(actions,"pack")
	# Safe carry actions don't need a selected target or proximity.
	if can_place:
		_add(actions,"place")
	elif wood_count>0:
		_add(actions,"drop")
	elif cup and target == "":
		_add(actions,"sip")
	return actions

static func _add(actions: Array[Dictionary], id: String) -> void:
	if actions.size()<2:
		actions.append({"id":id,"label":LABELS[id]})
