extends RefCounted
## Gameplay-only model. No drawing, UI, or dependence on the scene tree.
enum Tier { SMALL = 1, MEDIUM = 2, LARGE = 3 }
const CAPACITY := {Tier.LARGE: 1, Tier.MEDIUM: 2, Tier.SMALL: 4}
const LABEL := {Tier.LARGE: "large log", Tier.MEDIUM: "medium log", Tier.SMALL: "firewood"}
var piles: Dictionary = {} # Vector2i -> Array[int], largest first
var stumps: Dictionary = {} # Vector2i -> true
var carried_tier := 0
var carried_count := 0

func fell_tree(at: Vector2i) -> bool:
	if stumps.has(at):
		return false
	stumps[at] = true
	_add(at, Tier.LARGE, 1)
	return true

func has_wood(at: Vector2i) -> bool:
	return piles.has(at) and not piles[at].is_empty()

func pile_size(at: Vector2i) -> int:
	return piles.get(at, []).size()

func largest_at(at: Vector2i) -> int:
	return int(piles[at][0]) if has_wood(at) else 0

func _add(at: Vector2i, tier: int, amount: int) -> void:
	var pile: Array = piles.get(at, [])
	for i in amount:
		pile.append(tier)
	pile.sort()
	pile.reverse()
	piles[at] = pile

func split(at: Vector2i) -> int:
	var tier := largest_at(at)
	if tier <= Tier.SMALL:
		return 0
	piles[at].pop_front()
	_add(at, tier - 1, 2)
	return tier - 1

func pick_up(at: Vector2i) -> int:
	var tier := largest_at(at)
	if tier == 0 or (carried_count > 0 and carried_tier != tier):
		return 0
	var capacity: int = CAPACITY[tier] - carried_count
	var amount := 0
	while amount < capacity and largest_at(at) == tier:
		piles[at].pop_front()
		amount += 1
	if amount > 0:
		carried_tier = tier
		carried_count += amount
	if piles.has(at) and piles[at].is_empty():
		piles.erase(at)
	return amount

func drop(at: Vector2i) -> int:
	var amount := carried_count
	if amount == 0:
		return 0
	_add(at, carried_tier, amount)
	carried_tier = 0
	carried_count = 0
	return amount

func consume_firewood() -> bool:
	if carried_tier != Tier.SMALL or carried_count == 0:
		return false
	carried_count -= 1
	if carried_count == 0:
		carried_tier = 0
	return true

func carry_description() -> String:
	return "Empty hands" if carried_count == 0 else "%s x%d" % [LABEL[carried_tier], carried_count]
