extends Node
## Item ids map to {size: Vector2i, limit: int}. Coordinates start at zero.
signal changed
@export var bag_size := Vector2i(6, 4)
@export var bench_size := Vector2i(3, 3)
var _catalog := {}
var _recipes := []
var _items := {}
var _next := 1

func configure(catalog: Dictionary, recipes: Array) -> bool:
	if not _items.is_empty() or catalog.is_empty():
		return false
	for id in catalog:
		var spec = catalog[id]
		if not id is String or id.is_empty() or not spec is Dictionary:
			return false
		if not spec.get("size") is Vector2i or not spec.get("limit") is int:
			return false
		if spec["size"].x < 1 or spec["size"].y < 1 or spec.limit < 1:
			return false
	for r in recipes:
		if not r is Dictionary or not r.get("needs") is Dictionary or r.needs.is_empty():
			return false
		if not catalog.has(r.get("out")) or not r.get("count") is int or r.count < 1:
			return false
		for id in r.needs:
			if not catalog.has(id) or not r.needs[id] is int or r.needs[id] < 1:
				return false
	_catalog = catalog.duplicate(true)
	_recipes = recipes.duplicate(true)
	return true

func items() -> Dictionary:
	return _items.duplicate(true)

func _fits(state: Dictionary, item: Dictionary, skip := 0) -> bool:
	var area := Rect2i(item.pos, _catalog[item.id]["size"])
	if not Rect2i(Vector2i.ZERO, bench_size if item.bench else bag_size).encloses(area):
		return false
	for key in state:
		var other = state[key]
		if key != skip and other.bench == item.bench and area.intersects(Rect2i(other.pos, _catalog[other.id]["size"])):
			return false
	return true

func _insert(state: Dictionary, id: String, count: int, key: int) -> int:
	var limit: int = _catalog[id].limit
	for item in state.values():
		if not item.bench and item.id == id:
			var n := mini(limit - item.count, count)
			item.count += n
			count -= n
			if count == 0:
				return key
	for y in bag_size.y:
		for x in bag_size.x:
			var item := {"id":id, "count":mini(count, limit), "bench":false, "pos":Vector2i(x,y)}
			if _fits(state, item):
				state[key] = item
				key += 1
				count -= item.count
				if count == 0:
					return key
	return -1

func _commit(state: Dictionary, key: int) -> bool:
	if key < 0:
		return false
	_items = state
	_next = key
	changed.emit()
	return true

func add(id: String, count := 1) -> bool:
	if not _catalog.has(id) or count <= 0:
		return false
	var state := items()
	return _commit(state, _insert(state, id, count, _next))

func move(key: int, bench: bool, pos: Vector2i, amount := -1) -> bool:
	if not _items.has(key):
		return false
	var state := items()
	var src = state[key]
	if amount == -1:
		amount = src.count
	if amount < 1 or amount > src.count:
		return false
	var dst := {"id":src.id, "count":amount, "bench":bench, "pos":pos}
	var whole: bool = amount == src.count
	if not _fits(state, dst, key if whole else 0):
		return false
	if whole:
		state[key] = dst
		return _commit(state, _next)
	src.count -= amount
	state[_next] = dst
	return _commit(state, _next + 1)

func preview() -> Dictionary:
	var contents := {}
	for item in _items.values():
		if item.bench:
			contents[item.id] = contents.get(item.id, 0) + item.count
	for r in _recipes:
		if r.needs == contents:
			return r.duplicate(true)
	return {}

func craft() -> bool:
	var recipe := preview()
	if recipe.is_empty():
		return false
	var state := items()
	for key in state.keys():
		if state[key].bench:
			state.erase(key)
	return _commit(state, _insert(state, recipe.out, recipe.count, _next))

func clear_bench() -> bool:
	var state := items()
	var key := _next
	for k in state.keys():
		var item = state[k]
		if item.bench:
			state.erase(k)
			key = _insert(state, item.id, item.count, key)
			if key < 0:
				return false
	return _commit(state, key)

## Stage one recipe on an empty bench. Place larger ingredients first.
## Uses row-major first fit. On failure the original stacks are unchanged.
func stage_recipe(index: int) -> bool:
	if index < 0 or index >= _recipes.size():
		return false
	for item in _items.values():
		if item.bench:
			return false
	var state := items()
	var next := _next
	var needs: Dictionary = _recipes[index].needs
	var ids := needs.keys()
	ids.sort_custom(func(a, b): return _catalog[a]["size"].x * _catalog[a]["size"].y > _catalog[b]["size"].x * _catalog[b]["size"].y)
	for id in ids:
		var remaining: int = needs[id]
		for key in state.keys():
			var src = state[key]
			if src.id != id or src.bench:
				continue
			var take := mini(remaining, src.count)
			src.count -= take
			remaining -= take
			if src.count == 0:
				state.erase(key)
			if remaining == 0:
				break
		if remaining > 0:
			return false
		remaining = needs[id]
		for y in bench_size.y:
			for x in bench_size.x:
				var count := mini(remaining, _catalog[id].limit)
				var stack := {"id":id, "count":count, "bench":true, "pos":Vector2i(x,y)}
				if _fits(state, stack):
					state[next] = stack
					next += 1
					remaining -= count
					if remaining == 0:
						break
			if remaining == 0:
				break
		if remaining > 0:
			return false
	return _commit(state, next)
