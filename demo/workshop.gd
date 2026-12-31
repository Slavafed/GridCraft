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
var board = Board.new()
var selected := 0
var cells := []
var status: Label
var result: Label
var make_button: Button

func label_at(s, x, y, size, color):
	var l := Label.new()
	l.text = s
	l.position = Vector2(x,y)
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	add_child(l)
	return l

func box(tint):
	var style := StyleBoxFlat.new()
	style.bg_color = tint
	style.set_corner_radius_all(6)
	return style

func button_at(s,x,y,w,h,action):
	var b := Button.new()
	b.text = s
	b.position = Vector2(x,y)
	b.size = Vector2(w,h)
	b.add_theme_font_size_override("font_size",13)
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
	add_child(board)
	board.configure(CATALOG,RECIPES)
	for id in ["branch","flint","feather","herb","cloth"]:
		board.add(id)
	label_at("GRIDCRAFT     /     01",44,26,14,GOLD)
	label_at("Походная мастерская",42,51,32,PALE)
	label_at("РЮКЗАК    6 × 4",44,119,15,MINT)
	label_at("ВЕРСТАК    3 × 3",622,119,15,MINT)
	for bench in [false,true]:
		var dims = board.bench_size if bench else board.bag_size
		for y in dims.y:
			for x in dims.x:
				var pos := Vector2i(x,y)
				var b = button_at("",(622 if bench else 44)+80*x,151+80*y,76,76,click_cell.bind(bench,pos))
				cells.append([b,bench,pos])
	result = label_at("",622,403,17,GOLD)
	make_button = button_at("Создать",622,438,112,38,finish.bind(true))
	button_at("Очистить",746,438,112,38,finish.bind(false))
	button_at("Сначала",792,47,112,36,func(): get_tree().reload_current_scene())
	status = label_at("",44,485,17,GOLD)
	label_at("Ветка + кремень + перо   →   3 стрелы                 Трава + ткань   →   1 бинт",44,536,17,PALE)
	label_at("Выберите предмет, затем свободную клетку. Повторный клик отменяет выбор. Shift переносит одну штуку.",44,588,14,MINT)
	refresh("Перенесите ингредиенты на верстак.")

func at_cell(bench,pos):
	var state = board.items()
	for key in state:
		var item = state[key]
		if item.bench == bench and Rect2i(item.pos,CATALOG[item.id]["size"]).has_point(pos):
			return key
	return 0

func click_cell(bench,pos):
	var key = at_cell(bench,pos)
	if key != 0:
		selected = 0 if key == selected else key
		refresh("Выберите свободную клетку." if selected else "Выбор отменён.")
	elif selected:
		if board.move(selected,bench,pos,1 if Input.is_key_pressed(KEY_SHIFT) else -1):
			selected = 0
			refresh("")
		else:
			refresh("Предмет не помещается. Выберите другую клетку.")

func finish(make):
	selected = 0
	var ok = board.craft() if make else board.clear_bench()
	refresh(("Готово! Результат в рюкзаке." if make else "Материалы возвращены.") if ok else "Освободите место в рюкзаке.")

func refresh(message):
	status.text = message
	var state = board.items()
	for cell in cells:
		var b = cell[0]
		var key = at_cell(cell[1],cell[2])
		var color := Color("1e303b")
		b.text = ""
		if key:
			var item = state[key]
			color = Color("90612e") if selected == key else Color("28564f")
			b.text = NAMES[item.id] + ("\n× %s" % item.count if item.count > 1 else "") if item.pos == cell[2] else "│"
		b.add_theme_stylebox_override("normal",box(color))
	var recipe = board.preview()
	make_button.disabled = recipe.is_empty()
	result.text = "Нет рецепта" if recipe.is_empty() else "%s  × %s" % [NAMES[recipe.out],recipe.count]
