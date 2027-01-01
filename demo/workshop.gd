extends Control
const Board = preload("res://addons/gridcraft/board.gd")
const CATALOG = {
	"branch":{"size":Vector2i(1,2),"limit":1},
	"flint":{"size":Vector2i.ONE,"limit":5},
	"feather":{"size":Vector2i.ONE,"limit":5},
	"herb":{"size":Vector2i.ONE,"limit":5},
	"cloth":{"size":Vector2i.ONE,"limit":5},
	"wrap":{"size":Vector2i.ONE,"limit":5},
	"arrow":{"size":Vector2i(1,2),"limit":12}}
const RECIPES = [
	{"needs":{"branch":1,"flint":1,"feather":1},"out":"arrow","count":3},
	{"needs":{"herb":1,"cloth":1},"out":"wrap","count":1}]
const NAMES = {"branch":"Ветка","flint":"Кремень","feather":"Перо","herb":"Трава","cloth":"Ткань","arrow":"Стрелы","wrap":"Бинт"}
const GOLD = Color("f4c578")
const PALE = Color("e6eee8")
const MINT = Color("8ed8c5")
const ENGLISH = {
	"Ветка": "Branch",
	"Кремень": "Flint",
	"Перо": "Feather",
	"Трава": "Herb",
	"Ткань": "Cloth",
	"Стрелы": "Arrows",
	"Бинт": "Bandage",
	"Походная мастерская": "Field workshop",
	"РЮКЗАК    6 × 4": "BACKPACK    6 × 4",
	"ВЕРСТАК    3 × 3": "WORKBENCH    3 × 3",
	"Создать": "Craft",
	"Очистить": "Clear",
	"Повернуть": "Rotate",
	"Сохранить": "Save",
	"Загрузить": "Load",
	"Сначала": "Reset",
	"3 стрелы     /     Ветка + кремень + перо": "3 arrows     /     Branch + flint + feather",
	"1 бинт     /     Трава + ткань": "1 bandage     /     Herb + cloth",
	"Перетащите предмет или выберите его и свободную клетку   •   Shift — 1 шт.   •   R — поворот   •   Esc — отмена": "Drag or select an item and a free slot   •   Shift — one unit   •   R — rotate   •   Esc — cancel",
	"Выберите рецепт внизу или перенесите материалы вручную.": "Choose a recipe below or move materials by hand.",
	"Освободите верстак кнопкой «Очистить».": "Press Clear to empty the workbench first.",
	"Нажмите «Создать».": "Press Craft.",
	"Недостаточно материалов или места.": "Not enough materials or space.",
	"Выбор отменён.": "Selection cancelled.",
	"Стопка уже заполнена.": "This stack is full.",
	"В исходной стопке осталось %d шт.": "Units left in the original stack: %d",
	"Стопки объединены.": "Stacks merged.",
	"Выберите свободную клетку или стопку того же предмета.": "Choose a free slot or another stack of the same item.",
	"Для рецепта важны точные количества. Shift переносит одну штуку.": "Recipes need exact quantities. Hold Shift to transfer one unit.",
	"Предмет не помещается. Выберите другую клетку.": "This item will not fit. Try another slot.",
	"Готово! Результат в рюкзаке.": "Crafted! Check your backpack.",
	"Материалы возвращены.": "Materials returned.",
	"Освободите место в рюкзаке.": "Make room in your backpack.",
	"%s  ·  %d × %d  ·  %d шт.": "%s  ·  %d × %d  ·  Qty: %d",
	"%d / %d яч.": "%d / %d slots",
	"Нет рецепта": "No recipe",
	"Игра сохранена.": "Game saved.",
	"Ошибка записи.": "Could not save.",
	"Инвентарь восстановлен.": "Inventory restored.",
	"Сохранение отсутствует или повреждено.": "Save file missing or damaged.",
	"Сначала выберите предмет.": "Select an item first.",
	"Предмет повёрнут.": "Item rotated.",
	"Для поворота нет места.": "No room to rotate.",
	"Отпустите на свободной клетке. Shift переносит одну штуку.": "Drop on a free slot. Hold Shift to transfer one unit.",
	"Предмет перемещён.": "Item moved.",
	"Нет места.": "No space.",
	"Перенос отменён.": "Move cancelled."
}
var english := false
var cards := Control.new()
var language_button: Button

func localize(value: String) -> String:
	return ENGLISH.get(value, value) if english else value

func switch_language():
	english = not english
	for node in get_children():
		if node.has_meta("caption"):
			node.text = localize(node.get_meta("caption"))
	language_button.text = "RU" if english else "EN"
	refresh("Нажмите «Создать»." if not board.preview().is_empty() else "Выберите рецепт внизу или перенесите материалы вручную.")

var board = Board.new()
var selected := 0
var cells := []
var counter: Label
var status: Label
var result: Label
var make_button: Button

func label_at(s, x, y, size, color):
	var l := Label.new()
	l.set_meta("caption",s)
	l.text = localize(s)
	l.position = Vector2(x,y)
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	add_child(l)
	return l

func box(tint):
	var style := StyleBoxFlat.new()
	style.bg_color = tint
	style.set_corner_radius_all(8)
	style.set_border_width_all(1)
	style.border_color = tint.lightened(0.13)
	return style

func button_at(s,x,y,w,h,action):
	var b := Button.new()
	b.set_meta("caption",s)
	b.text = localize(s)
	b.position = Vector2(x,y)
	b.size = Vector2(w,h)
	b.add_theme_font_size_override("font_size",14)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_stylebox_override("disabled",box(Color("1d2b35")))
	b.add_theme_stylebox_override("pressed",box(Color("99652d")))
	b.add_theme_stylebox_override("normal",box(Color("28564f")))
	b.add_theme_stylebox_override("hover",box(Color("427368")))
	b.pressed.connect(action)
	add_child(b)
	return b

func _ready():
	var bg := ColorRect.new()
	bg.color = Color("101c23")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	populate()
	label_at("GRIDCRAFT     /     0.5.0",44,26,14,GOLD)
	label_at("Походная мастерская",42,47,28,PALE)
	label_at("РЮКЗАК    6 × 4",44,119,15,MINT)
	counter = label_at("",425,119,15,GOLD)
	label_at("ВЕРСТАК    3 × 3",622,119,15,MINT)
	for bench in [false,true]:
		var dims = board.bench_size if bench else board.bag_size
		for y in dims.y:
			for x in dims.x:
				var pos := Vector2i(x,y)
				var b = button_at("",(622 if bench else 44)+80*x,151+80*y,76,76,click_cell.bind(bench,pos))
				b.set_drag_forwarding(start_drag.bind(bench,pos,b), can_drop.bind(bench,pos), drop.bind(bench,pos))
				b.mouse_entered.connect(highlight.bind(bench,pos))
				b.mouse_exited.connect(reset_colors)
				cells.append([b,bench,pos])
	cards.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cards)
	language_button = button_at("EN",846,106,58,34,switch_language)
	result = label_at("",622,403,17,GOLD)
	make_button = button_at("Создать",622,438,112,38,finish.bind(true))
	button_at("Очистить",746,438,112,38,finish.bind(false))
	button_at("Повернуть",422,47,114,36,turn_item)
	button_at("Сохранить",544,47,116,36,persist.bind(true))
	button_at("Загрузить",668,47,116,36,persist.bind(false))
	button_at("Сначала",792,47,112,36,restart)
	status = label_at("",44,485,17,GOLD)
	button_at("3 стрелы     /     Ветка + кремень + перо",44,532,418,45,stage.bind(0))
	button_at("1 бинт     /     Трава + ткань",476,532,428,45,stage.bind(1))
	label_at("Перетащите предмет или выберите его и свободную клетку   •   Shift — 1 шт.   •   R — поворот   •   Esc — отмена",44,593,15,MINT)
	refresh("Выберите рецепт внизу или перенесите материалы вручную.")

func restart():
	selected = 0
	remove_child(board)
	board.queue_free()
	board = Board.new()
	populate()
	refresh("Выберите рецепт внизу или перенесите материалы вручную.")

func stage(index):
	selected = 0
	if board.items().values().any(func(item): return item.bench):
		refresh("Освободите верстак кнопкой «Очистить».")
		return
	refresh("Нажмите «Создать»." if board.stage_recipe(index) else "Недостаточно материалов или места.")

func _unhandled_key_input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_R:
		turn_item()
	elif event.is_action_pressed("ui_cancel"):
		selected = 0
		refresh("Выбор отменён.")

func reset_colors():
	for card in cards.get_children():
		card.self_modulate = Color.WHITE
	for cell in cells:
		cell[0].self_modulate = Color.WHITE

func highlight(bench, pos, offset := Vector2i.ZERO):
	reset_colors()
	if not selected:
		return false
	var target = at_cell(bench,pos)
	var merging = target and target != selected
	var item = board.items()[target if merging else selected]
	pos = item.pos if merging else pos - offset
	var area := Rect2i(pos, board.footprint(item))
	var amount := 1 if Input.is_key_pressed(KEY_SHIFT) else -1
	var valid = board.merge_count(selected,target,amount) > 0 if merging else board.can_move(selected,bench,pos,amount)
	for cell in cells:
		if cell[1] == bench and area.has_point(cell[2]):
			cell[0].self_modulate = Color(0.7,1.8,1.25) if valid else Color(2.2,0.6,0.6)
			for card in cards.get_children():
				if card.get_rect().has_point(cell[0].position):
					card.self_modulate = cell[0].self_modulate
	return valid

func at_cell(bench,pos):
	var state = board.items()
	for key in state:
		var item = state[key]
		if item.bench == bench and Rect2i(item.pos,board.footprint(item)).has_point(pos):
			return key
	return 0

func combine(target):
	var amount := 1 if Input.is_key_pressed(KEY_SHIFT) else -1
	if not board.merge(selected,target,amount):
		refresh("Стопка уже заполнена.")
		return
	var left = board.items().get(selected)
	selected = 0
	refresh(localize("В исходной стопке осталось %d шт.") % left.count if left else "Стопки объединены.")

func click_cell(bench,pos):
	var key = at_cell(bench,pos)
	if key and selected and key != selected and board.items()[key].id == board.items()[selected].id:
		combine(key)
	elif key != 0:
		selected = 0 if key == selected else key
		refresh("Выберите свободную клетку или стопку того же предмета." if selected else "Выбор отменён.")
	elif selected:
		if board.move(selected,bench,pos,1 if Input.is_key_pressed(KEY_SHIFT) else -1):
			selected = 0
			refresh("Нажмите «Создать»." if not board.preview().is_empty() else "Для рецепта важны точные количества. Shift переносит одну штуку.")
		else:
			refresh("Предмет не помещается. Выберите другую клетку.")

func finish(make):
	selected = 0
	var ok = board.craft() if make else board.clear_bench()
	refresh(("Готово! Результат в рюкзаке." if make else "Материалы возвращены.") if ok else "Освободите место в рюкзаке.")

func refresh(message):
	reset_colors()
	status.text = localize(message)
	for card in cards.get_children():
		cards.remove_child(card)
		card.queue_free()
	var used := 0
	var state = board.items()
	for cell in cells:
		var b = cell[0]
		var key = at_cell(cell[1],cell[2])
		var color := Color("1e303b")
		b.text = ""
		b.tooltip_text = ""
		if key:
			var item = state[key]
			if not item.bench:
				used += 1
			var dims = board.footprint(item)
			b.tooltip_text = localize("%s  ·  %d × %d  ·  %d шт.") % [localize(NAMES[item.id]),dims.x,dims.y,item.count]
			color = Color("90612e") if selected == key else Color("28564f")
			if item.pos == cell[2]:
				var caption = localize(NAMES[item.id]) + ("\n× %s" % item.count if item.count > 1 else "")
				if dims == Vector2i.ONE:
					b.text = caption
				else:
					var card := Button.new()
					card.text = caption
					card.position = b.position
					card.size = Vector2(dims * 80 - Vector2i(4,4))
					card.mouse_filter = Control.MOUSE_FILTER_IGNORE
					card.focus_mode = Control.FOCUS_NONE
					card.add_theme_font_size_override("font_size",14)
					card.add_theme_stylebox_override("normal",box(color))
					cards.add_child(card)
		b.add_theme_stylebox_override("normal",box(color))
	counter.text = localize("%d / %d яч.") % [used,board.bag_size.x * board.bag_size.y]
	var recipe = board.preview()
	make_button.disabled = recipe.is_empty()
	make_button.add_theme_stylebox_override("normal",box(Color("f4c578")))
	make_button.add_theme_stylebox_override("hover",box(Color("ffdc98")))
	make_button.add_theme_color_override("font_color",Color("101c23"))
	make_button.add_theme_color_override("font_hover_color",Color("101c23"))
	result.text = localize("Нет рецепта") if recipe.is_empty() else "%s  × %s" % [localize(NAMES[recipe.out]),recipe.count]

const SAVE_PATH = "user://gridcraft-demo.json"

func persist(write):
	selected = 0
	if write:
		refresh("Игра сохранена." if board.save_game(SAVE_PATH) else "Ошибка записи.")
	else:
		refresh("Инвентарь восстановлен." if board.load_game(SAVE_PATH) else "Сохранение отсутствует или повреждено.")

func turn_item():
	if not selected:
		refresh("Сначала выберите предмет.")
		return
	refresh("Предмет повёрнут." if board.rotate(selected) else "Для поворота нет места.")

func start_drag(_point, bench, pos, button):
	var key = at_cell(bench,pos)
	if not key:
		return null
	selected = key
	var item = board.items()[key]
	var ghost := Label.new()
	ghost.text = localize(NAMES[item.id])
	ghost.modulate = GOLD
	button.set_drag_preview(ghost)
	refresh("Отпустите на свободной клетке. Shift переносит одну штуку.")
	return {"owner":self,"key":key,"offset":pos-item.pos}

func can_drop(_point, data, bench, pos):
	if not data is Dictionary or data.get("owner") != self or not selected or data.get("key") != selected:
		return false
	return highlight(bench,pos,data.offset)

func drop(point, data, bench, pos):
	if can_drop(point,data,bench,pos):
		var target = at_cell(bench,pos)
		if target and target != selected:
			combine(target)
			return
		var ok = board.move(selected,bench,pos-data.offset,1 if Input.is_key_pressed(KEY_SHIFT) else -1)
		selected = 0
		refresh("Предмет перемещён." if ok else "Нет места.")

func _notification(what):
	if what == NOTIFICATION_DRAG_END and selected:
		selected = 0
		refresh("Перенос отменён.")

func populate():
	add_child(board)
	board.configure(CATALOG,RECIPES)
	for id in ["branch","flint","feather","herb","cloth"]:
		board.add(id, 2 if id in ["herb","cloth"] else 1)
