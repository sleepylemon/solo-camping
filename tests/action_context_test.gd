extends SceneTree
const Context = preload("res://scripts/campsite/action_context.gd")
const WoodSystem = preload("res://scripts/campsite/wood_system.gd")
var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func expect(s: Dictionary, ids: Array, reason: String) -> void:
	var actions := Context.resolve(s)
	var actual: Array[String] = []
	for action in actions:
		actual.append(action.id)
	if actual!=ids or actions.size()>2:
		errors.append("%s: expected %s, got %s" % [reason,str(ids),str(actual)])
	for action in actions:
		if not action.has("label") or str(action.label).is_empty() or action.has("disabled"):
			errors.append("%s: malformed action %s" % [reason,str(action)])

func _run() -> void:
	var idle := {"settled":true}
	expect(idle,[],"No generic action while idle")
	for gate in ["busy","moving","overlay"]:
		var blocked := {"settled":true,"near":true,"target":"tree"}
		blocked[gate]=true
		expect(blocked,[],"Hide while "+gate)
	expect({"settled":false,"near":true,"target":"tree"},[],"Unsettled")
	expect({"settled":true,"seated":true},["stand"],"Rest")
	expect({"settled":true,"seated":true,"cup":true},["sip","stand"],"Seated cup")
	expect({"settled":true,"cup":true},["sip"],"Standing cup")

	expect({"settled":true,"near":true,"target":"tree"},["chop"],"Tree")
	expect({"settled":true,"target":"tree"},[],"Far tree")
	expect({"settled":true,"near":true,"target":"tree","wood_count":1,"wood_tier":WoodSystem.Tier.LARGE},["drop"],"Hands full tree")
	expect({"settled":true,"near":true,"target":"wood","can_pick":true,"can_split":true},["pick","split"],"Log")
	expect({"settled":true,"near":true,"target":"wood","can_pick":true,"can_split":true,"wood_count":1,"wood_tier":WoodSystem.Tier.MEDIUM},["pick","drop"],"Compatible partial carry")
	expect({"settled":true,"near":true,"target":"wood","wood_count":1},["drop"],"Incompatible/full carry")
	expect({"settled":true,"near":true,"target":"wood","can_pick":true,"can_split":true,"cup":true},[],"Cup blocks wood")
	expect({"settled":true,"near":true,"target":"suv"},["trunk"],"Trunk")
	expect({"settled":true,"near":true,"target":"suv","held":"tent"},["trunk","place"],"Return or place")
	expect({"settled":true,"target":"suv","held":"tent"},["place"],"Far place")
	expect({"settled":true,"held":"chair","placement":"chair"},["cancel"],"Chair placement mode")
	expect({"settled":true,"held":"table","placement":"table"},["rotate","cancel"],"Table placement mode")
	expect({"settled":true,"held":"coffee"},[],"Coffee must be mounted")
	expect({"settled":true,"near":true,"target":"table","held":"coffee"},["set_coffee"],"Mount coffee")
	expect({"settled":true,"near":true,"target":"table","coffee_on":true},["brew","pack_coffee"],"Mounted coffee")
	expect({"settled":true,"near":true,"target":"table","coffee_on":true,"held":"coffee"},[],"Cannot mount second coffee box")
	expect({"settled":true,"near":true,"target":"table"},["pack"],"Vacant table")
	expect({"settled":true,"near":true,"target":"chair"},["sit","pack"],"Chair")
	expect({"settled":true,"near":true,"target":"chair","cup":true},["sit"],"Chair with cup")
	expect({"settled":true,"near":true,"target":"tent"},["pack"],"Tent")
	expect({"settled":true,"near":true,"target":"fire","fire_lit":true},["douse"],"Lit fire")
	expect({"settled":true,"near":true,"target":"fire","fire_fuel":9.0},["light","pack"],"Unlit fire with fuel")
	expect({"settled":true,"near":true,"target":"fire"},["pack"],"Extinguished fire")
	expect({"settled":true,"near":true,"target":"fire","wood_count":2,"wood_tier":WoodSystem.Tier.SMALL},["feed","drop"],"Small wood can feed empty fire")
	expect({"settled":true,"near":true,"target":"fire","fire_lit":true,"wood_count":2,"wood_tier":WoodSystem.Tier.SMALL},["feed","douse"],"Feed lit fire")
	expect({"settled":true,"near":true,"target":"fire","fire_lit":true,"wood_count":1,"wood_tier":WoodSystem.Tier.LARGE},["douse","drop"],"Large log cannot feed")
	expect({"settled":true,"target":"fire","wood_count":2,"wood_tier":WoodSystem.Tier.SMALL},["drop"],"Far fire cannot feed")
	for error in errors:
		push_error(error)
	print("Action context test: ","PASS" if errors.is_empty() else "FAIL")
	quit(0 if errors.is_empty() else 1)
