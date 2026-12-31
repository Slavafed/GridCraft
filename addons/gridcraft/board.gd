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

func footprint(item: Dictionary) -> Vector2i:
	var dims: Vector2i = _catalog[item.id]["size"]
	return Vector2i(dims.y, dims.x) if item.get("rotated", false) else dims

func rotate(key: int) -> bool:
	if not _items.has(key):
		return false
	var state := items()
	var item = state[key]
	item.rotated = not item.get("rotated", false)
	if not _fits(state, item, key):
		return false
	return _commit(state, _next)

func _fits(state: Dictionary, item: Dictionary, skip := 0) -> bool:
	var area := Rect2i(item.pos, footprint(item))
	if not Rect2i(Vector2i.ZERO, bench_size if item.bench else bag_size).encloses(area):
		return false
	for key in state:
		var other = state[key]
		if key != skip and other.bench == item.bench and area.intersects(Rect2i(other.pos, footprint(other))):
			return false
	return true

func _insert(state: Dictionary, id: String, count: int, key: int, rotated := false) -> int:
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
			var item := {"id":id, "rotated":rotated, "count":mini(count, limit), "bench":false, "pos":Vector2i(x,y)}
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
	if not can_move(key,bench,pos,amount):
		return false
	var state := items()
	var src = state[key]
	if amount == -1:
		amount = src.count
	var dst := {"id":src.id, "rotated":src.get("rotated",false), "count":amount, "bench":bench, "pos":pos}
	var whole: bool = amount == src.count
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
			key = _insert(state, item.id, item.count, key, item.rotated)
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
				var stack := {"id":id, "rotated":false, "count":count, "bench":true, "pos":Vector2i(x,y)}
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

## Store only data. Stack keys are local handles, refreshed on load.
func save_game(path: String) -> bool:
	var rows := []
	for item in _items.values():
		rows.append([item.id, item.count, item.bench, item.pos.x, item.pos.y, item.rotated])
	var data := JSON.stringify({"version":1, "stacks":rows})
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(data)
	file.flush()
	var ok := file.get_error() == OK
	file.close()
	if not ok:
		return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(path)) == OK

func _integer(value, high: int) -> bool:
	return (value is float or value is int) and value >= 0 and value <= high and value == floor(value)

func load_game(path: String) -> bool:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or _catalog.is_empty():
		return false
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		return false
	var data = parser.data
	if not data is Dictionary or not _integer(data.get("version"),1) or data.version != 1 or not data.get("stacks") is Array:
		return false
	var state := {}
	var key := _next
	for row in data.stacks:
		if not row is Array or row.size() != 6 or not row[0] is String or not _catalog.has(row[0]):
			return false
		if not row[2] is bool or not row[5] is bool:
			return false
		var grid := bench_size if row[2] else bag_size
		if not _integer(row[1], _catalog[row[0]].limit) or row[1] < 1:
			return false
		if not _integer(row[3],grid.x - 1) or not _integer(row[4],grid.y - 1):
			return false
		var item := {"id":row[0], "count":int(row[1]), "bench":row[2], "pos":Vector2i(int(row[3]),int(row[4])), "rotated":row[5]}
		if not _fits(state,item):
			return false
		state[key] = item
		key += 1
	return _commit(state,key)

func can_move(key: int, bench: bool, pos: Vector2i, amount := -1) -> bool:
	if not _items.has(key):
		return false
	var item: Dictionary = _items[key].duplicate()
	if amount == -1:
		amount = item.count
	if amount < 1 or amount > item.count:
		return false
	item.pos = pos
	item.bench = bench
	return _fits(_items,item,key if amount == item.count else 0)

## With amount = -1, fill available capacity. Explicit amounts are all-or-nothing.
func merge_count(source: int, target: int, amount := -1) -> int:
	if source == target or not _items.has(source) or not _items.has(target):
		return 0
	var src = _items[source]
	var dst = _items[target]
	if src.id != dst.id:
		return 0
	var capacity := mini(src.count, _catalog[src.id].limit - dst.count)
	if amount == -1:
		return capacity
	return amount if amount > 0 and amount <= capacity else 0

func merge(source: int, target: int, amount := -1) -> bool:
	var transfer := merge_count(source, target, amount)
	if transfer == 0:
		return false
	var state := items()
	state[target].count += transfer
	state[source].count -= transfer
	if state[source].count == 0:
		state.erase(source)
	return _commit(state, _next)
